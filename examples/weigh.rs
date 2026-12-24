//! A window to weigh: `weigh empty|images|still|live [how many are touched] [front]`. `images` shows the same
//! pictures as plain files. `live` touches the emoji by itself from second 5
//! to 13, one after the other, and then leaves them alone. Each second it prints
//! the frames drawn. `weigh first` times the first pictures, without a window.
use std::time::{Duration, Instant};

use gpui::{prelude::*, *};
use livemoji::{Emoji, Pose, Stage, gpui::livemoji};

static FRAMES: std::sync::atomic::AtomicU32 = std::sync::atomic::AtomicU32::new(0);

struct Weigh {
    mode: String,
    spots: Vec<Point<Pixels>>,
}

impl Render for Weigh {
    fn render(&mut self, _: &mut Window, _: &mut Context<Self>) -> impl IntoElement {
        FRAMES.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        let ground = div().size_full().flex().flex_wrap().content_start().bg(rgb(0xffffff));
        match self.mode.as_str() {
            "empty" => ground,
            "images" => ground.children(Emoji::all().iter().map(|e| {
                let file = format!("{}/sprites/{}.png", env!("CARGO_MANIFEST_DIR"), e.id);
                img(std::path::PathBuf::from(file)).size(px(72.))
            })),
            m => ground.children(
                Emoji::all().iter().enumerate().map(|(i, e)| livemoji(i, e).size(px(72.)).still(m == "still")),
            ),
        }
    }
}

/// How long the first picture of a touched emoji takes.
fn first() {
    for (i, e) in Emoji::all().iter().enumerate().take(8) {
        let start = Instant::now();
        let ticket = Stage::global().ticket(e);
        Stage::global().draw(&ticket, Pose::REST, 72);
        while ticket.take().is_none() {
            std::thread::sleep(Duration::from_millis(1));
        }
        let what = if i == 0 { " with opening the card" } else { "" };
        println!("{}: first picture after {} ms{what}", e.id, start.elapsed().as_millis());
    }
}

fn main() {
    let mode = std::env::args().nth(1).unwrap_or("live".into());
    if mode == "first" {
        return first();
    }
    let count = std::env::args().nth(2).and_then(|n| n.parse().ok()).unwrap_or(Emoji::all().len()).clamp(1, Emoji::all().len());
    gpui_platform::application().run(move |cx| {
        let bounds = Bounds::centered(None, size(px(576.), px(72. * Emoji::all().len().div_ceil(8) as f32)), cx);
        let options = WindowOptions { window_bounds: Some(WindowBounds::Windowed(bounds)), focus: std::env::args().any(|a| a == "front"), ..Default::default() };
        let live = mode == "live";
        let spots = (0..Emoji::all().len()).map(|i| point(px(36. + 72. * (i % 8) as f32), px(36. + 72. * (i / 8) as f32))).collect();
        let window = cx.open_window(options, |_, cx| cx.new(|_| Weigh { mode, spots })).unwrap();
        cx.on_window_closed(|cx, _| cx.quit()).detach();
        std::thread::spawn(|| {
            loop {
                std::thread::sleep(Duration::from_secs(1));
                print!("{} ", FRAMES.swap(0, std::sync::atomic::Ordering::Relaxed));
                let _ = std::io::Write::flush(&mut std::io::stdout());
            }
        });
        cx.spawn(async move |cx| {
            let wait = |cx: &AsyncApp, ms| cx.background_executor().timer(Duration::from_millis(ms));
            wait(cx, 5000).await;
            for step in 0..240 {
                if !live {
                    break;
                }
                let _ = window.update(cx, |w, window, cx| {
                    let spot = w.spots[step * count / 240] + point(px((step % 10) as f32 * 4. - 18.), px(0.));
                    window.dispatch_event(
                        PlatformInput::MouseMove(MouseMoveEvent { position: spot, ..Default::default() }),
                        cx,
                    );
                    if step % (240 / count).min(60) == 2 {
                        let e = MouseDownEvent { position: spot, click_count: 1, ..Default::default() };
                        window.dispatch_event(PlatformInput::MouseDown(e), cx);
                    }
                });
                wait(cx, 33).await;
            }
            let _ = window.update(cx, |_, window, cx| {
                let away = MouseMoveEvent { position: point(px(-50.), px(-50.)), ..Default::default() };
                window.dispatch_event(PlatformInput::MouseMove(away), cx);
            });
            wait(cx, 27000).await;
            cx.update(|cx| cx.quit());
        })
        .detach();
        cx.activate(std::env::args().any(|a| a == "front"));
    });
}
