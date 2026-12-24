//! Draws moving emoji on a thread of its own, so the app never waits.
use std::{
    collections::HashMap,
    sync::{Arc, LazyLock, Mutex, mpsc},
    thread,
    time::{Duration, Instant},
};

use crate::{
    Emoji, Picture, Pose, Renderer,
    render::{Job, RenderError, live_grid},
};

/// After this long without work the graphics card is let go, with its memory.
const REST: Duration = Duration::from_secs(10);
/// A card lost again within this time is left alone for as long, or opening it
/// over and over would keep the processor busy.
const CALM: Duration = Duration::from_secs(30);

/// A thread that owns the graphics card and draws on demand. It starts with
/// the first request.
pub struct Stage {
    send: mpsc::Sender<Request>,
}

struct Request {
    job: Job,
    slot: Arc<Mutex<Slot>>,
}

#[derive(Default)]
struct Slot {
    waiting: bool,
    picture: Option<Picture>,
    broken: bool,
}

/// The place where one emoji on screen gets its pictures.
pub struct Ticket {
    emoji: &'static Emoji,
    slot: Arc<Mutex<Slot>>,
}

impl Stage {
    /// The one stage of the app. All emoji share it, and so one graphics device.
    pub fn global() -> &'static Stage {
        static STAGE: LazyLock<Stage> = LazyLock::new(|| {
            let (send, receive) = mpsc::channel();
            // Without the thread every request fails, and emoji stay still pictures.
            let _ = thread::Builder::new().name("livemoji".into()).spawn(move || work(&receive));
            Stage { send }
        });
        &STAGE
    }

    /// A place for one emoji on screen.
    pub fn ticket(&self, emoji: &'static Emoji) -> Ticket {
        Ticket { emoji, slot: Arc::default() }
    }

    /// Asks for a picture, unless the last one is still being drawn. Returns
    /// whether it was asked for.
    pub fn draw(&self, ticket: &Ticket, pose: Pose, px: u32) -> bool {
        let mut slot = lock(&ticket.slot);
        if slot.waiting || slot.broken {
            return false;
        }
        let job = Job { emoji: ticket.emoji, pose, px: px.clamp(8, 1024), grid: 0 };
        slot.waiting = self.send.send(Request { job, slot: ticket.slot.clone() }).is_ok();
        slot.broken = !slot.waiting;
        slot.waiting
    }
}

impl Ticket {
    /// The newest picture, once.
    pub fn take(&self) -> Option<Picture> {
        lock(&self.slot).picture.take()
    }

    /// Whether this emoji cannot be drawn here. Its still picture remains.
    pub fn broken(&self) -> bool {
        lock(&self.slot).broken
    }
}

fn lock(slot: &Mutex<Slot>) -> std::sync::MutexGuard<'_, Slot> {
    slot.lock().unwrap_or_else(|e| e.into_inner())
}

fn work(receive: &mpsc::Receiver<Request>) {
    let mut renderer: Option<Renderer> = None;
    // Tried in vain: do not ask the system again for every mouse move.
    let mut hopeless = false;
    let mut paces: HashMap<&str, Pace> = HashMap::new();
    let mut lost: Option<Instant> = None;
    let mut closed: Option<Instant> = None;
    loop {
        let first = if renderer.is_some() {
            match receive.recv_timeout(REST) {
                Ok(r) => r,
                Err(mpsc::RecvTimeoutError::Timeout) => {
                    renderer = None;
                    continue;
                }
                Err(mpsc::RecvTimeoutError::Disconnected) => return,
            }
        } else {
            match receive.recv() {
                Ok(r) => r,
                Err(_) => return,
            }
        };
        let mut batch = vec![first];
        batch.extend(receive.try_iter().take(63));
        if closed.is_some_and(|c| c.elapsed() > CALM) {
            closed = None;
        }
        if renderer.is_none() && !hopeless && closed.is_none() {
            renderer = Renderer::new().ok();
            hopeless = renderer.is_none();
        }
        let Some(r) = renderer.as_mut() else {
            batch.iter().for_each(|b| fail(b));
            continue;
        };
        // A shader that does not compile must not stop the others.
        batch.retain(|b| {
            let good = r.prepare(b.job.emoji).is_ok();
            if !good {
                fail(b);
            }
            good
        });
        if batch.is_empty() {
            continue;
        }
        let mut jobs: Vec<Job> = batch.iter().map(|b| b.job).collect();
        for j in &mut jobs {
            j.grid = paces.entry(j.emoji.id).or_default().grid(j.px);
        }
        let start = Instant::now();
        match r.draw_all(&jobs) {
            Ok(pictures) => {
                let each = start.elapsed() / jobs.len() as u32;
                for j in &jobs {
                    paces.entry(j.emoji.id).or_default().took(each);
                }
                for (b, picture) in batch.iter().zip(pictures) {
                    let mut slot = lock(&b.slot);
                    slot.waiting = false;
                    slot.picture = Some(picture);
                }
            }
            Err(e) => {
                // A lost device (sleep, driver update) is opened again with the next request.
                let again = matches!(e, RenderError::Lost(_));
                renderer = None;
                let now = Instant::now();
                if lost.replace(now).is_some_and(|l| now - l < CALM) {
                    closed = Some(now);
                }
                for b in &batch {
                    if again { lock(&b.slot).waiting = false } else { fail(b) }
                }
            }
        }
    }
}

/// Makes an emoji coarser where the machine draws it too slowly.
#[derive(Default)]
struct Pace {
    slow: u32,
    less: u32,
}

impl Pace {
    /// Longer than this for one picture is slow.
    const SLOW: Duration = Duration::from_millis(8);

    fn grid(&self, px: u32) -> u32 {
        let least = if px <= 48 { 2 } else { 1 };
        live_grid(px).saturating_sub(self.less).max(least)
    }

    /// One slow picture may be chance, or the first after loading.
    fn took(&mut self, time: Duration) {
        self.slow = if time > Self::SLOW { self.slow + 1 } else { 0 };
        if self.slow == 4 && self.less < 2 {
            *self = Pace { slow: 0, less: self.less + 1 };
        }
    }
}

fn fail(r: &Request) {
    let mut slot = lock(&r.slot);
    slot.waiting = false;
    slot.broken = true;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn slow_machines_get_coarser_pictures() {
        let mut p = Pace::default();
        for _ in 0..3 {
            p.took(Duration::from_millis(30));
        }
        p.took(Duration::from_millis(1));
        assert_eq!(p.grid(72), 3);
        for _ in 0..20 {
            p.took(Duration::from_millis(30));
        }
        assert_eq!((p.grid(72), p.grid(20)), (1, 2));
    }
}
