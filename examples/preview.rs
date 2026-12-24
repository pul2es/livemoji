//! Draws a sheet of an emoji straight from its file, to judge it by eye:
//! `preview <id>... [--out dir]`. It reads the shaders from disk each time, so
//! no build is needed after changing them. `preview --all` draws an overview.
//! `--software` draws on the processor, slower than any graphics card.
use std::{fs, path::Path, time::Instant};

use livemoji::{Motion, Picture, Pose, Recipe, Renderer};

struct Sheet { w: usize, h: usize, rgb: Vec<u8> }
impl Sheet {
    fn new(w: usize, h: usize, c: [u8; 3]) -> Self { Self { w, h, rgb: c.repeat(w * h) } }
    fn fill(&mut self, x: usize, y: usize, w: usize, h: usize, c: [u8; 3]) {
        for j in y..(y + h).min(self.h) { for i in x..(x + w).min(self.w) { let k = (j * self.w + i) * 3; self.rgb[k..k + 3].copy_from_slice(&c); } }
    }
    fn put(&mut self, p: &Picture, x: usize, y: usize, scale: usize) {
        let n = p.px as usize;
        for j in 0..n * scale { for i in 0..n * scale {
            let (dx, dy) = (x + i, y + j);
            if dx >= self.w || dy >= self.h { continue }
            let s = &p.bgra[((j / scale) * n + i / scale) * 4..][..4]; let a = s[3] as u32;
            let d = &mut self.rgb[(dy * self.w + dx) * 3..][..3];
            for c in 0..3 { d[c] = ((s[2 - c] as u32 * a + d[c] as u32 * (255 - a)) / 255) as u8; }
        } }
    }
    fn save(&self, path: &Path) {
        let mut e = png::Encoder::new(fs::File::create(path).unwrap(), self.w as u32, self.h as u32);
        e.set_color(png::ColorType::Rgb);
        e.write_header().unwrap().write_image_data(&self.rgb).unwrap();
        println!("wrote {}", path.display());
    }
}
const WHITE: [u8; 3] = [255; 3];
const DARK: [u8; 3] = [27, 26, 25];

fn main() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let mut ids = vec![]; let mut out = root.join("preview"); let mut all = false; let mut software = false;
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() { "--out" => out = args.next().expect("a folder").into(), "--all" => all = true, "--software" => software = true, _ => ids.push(a) }
    }
    if all {
        ids = fs::read_dir(root.join("emoji")).unwrap().filter_map(|f| f.unwrap().file_name().to_str()?.strip_suffix(".wgsl").map(str::to_owned)).collect();
        ids.sort();
    }
    fs::create_dir_all(&out).unwrap();
    let shared = |n: &str| fs::read_to_string(root.join("shaders").join(n)).unwrap();
    let (common, face, march) = (shared("common.wgsl"), shared("face.wgsl"), shared("march.wgsl"));
    let mut r = if software { Renderer::software() } else { Renderer::new() }.expect("a graphics card");
    println!("card: {}", r.adapter());
    let mut good = vec![]; let mut bad = 0;
    for id in ids {
        let own = fs::read_to_string(root.join("emoji").join(format!("{id}.wgsl"))).unwrap();
        let recipe = match Recipe::parse(&own) { Ok(x) => x, Err(e) => { println!("{id}: header: {e}"); bad += 1; continue } };
        let source = livemoji_assemble(&common, &face, &march, &own, recipe.kind);
        let start = Instant::now();
        if let Err(e) = r.compile(&id, &source) {
            let before = source.lines().count() - own.lines().count();
            println!("{id}: {e}\n(line numbers count the shared part: subtract {before} for emoji/{id}.wgsl)"); bad += 1; continue
        }
        let compiled = start.elapsed();
        let job = |pose, px, grid| (id.as_str(), recipe.zoom, pose, px, false, grid);
        let time = |r: &mut Renderer, px, grid| {
            let list = vec![job(Pose::REST, px, grid); 16];
            r.draw_named(&list).unwrap();
            let t = Instant::now();
            for _ in 0..4 { r.draw_named(&list).unwrap(); }
            t.elapsed().as_secs_f64() * 1000. / 64.
        };
        println!("{id}: compiled in {:.0} ms, a frame takes {:.3} ms at 128 px, {:.3} ms at 512 px", compiled.as_secs_f64() * 1e3, time(&mut r, 128, 3), time(&mut r, 512, 1));
        good.push((id.clone(), recipe.clone()));
        if all { continue }
        sheet(&mut r, &id, &recipe, &out);
    }
    if all {
        let cols = 6; let cell = 180;
        let rows = good.len().div_ceil(cols);
        let mut s = Sheet::new(cols * cell, rows * cell + rows * 40, WHITE);
        s.fill(cols / 2 * cell, 0, cols * cell, 9999, DARK);
        for (i, (id, rc)) in good.iter().enumerate() {
            let (x, y) = (i % cols * cell, i / cols * (cell + 40));
            let p = r.draw_named(&[(id, rc.zoom, Pose::REST, 160, false, 4), (id, rc.zoom, Pose::REST, 72, true, 8)]).unwrap();
            s.put(&p[0], x + 10, y + 5, 1);
            for (k, px) in [32, 20, 16].into_iter().enumerate() { s.put(&p[1].scaled(px), x + 40 + k * 40, y + 175, 1); }
        }
        s.save(&out.join("all.png"));
        println!("order: {}", good.iter().map(|g| g.0.as_str()).collect::<Vec<_>>().join(" "));
    }
    if bad > 0 { std::process::exit(1) }
}

use livemoji::assemble as livemoji_assemble;

/// Left: large, at rest. Right: turned four ways, a click over time, then twice
/// touched for a while and twice clicked while turned.
/// Bottom: true sizes on both grounds, and 20 px enlarged.
fn sheet(r: &mut Renderer, id: &str, rc: &Recipe, out: &Path) {
    let z = rc.zoom;
    let mut s = Sheet::new(1240, 1065, WHITE);
    s.fill(620, 845, 620, 220, DARK);
    let big = r.draw_named(&[(id, z, Pose::REST, 620, false, 3)]).unwrap();
    s.put(&big[0], 0, 10, 1);
    let mut poses = vec![];
    for (x, y) in [(-1., 0.), (1., 0.), (0., -1.), (0.8, 1.)] {
        poses.push(Pose { look: [x * rc.turn, y * rc.turn * 0.8], warm: 1.0, time: 0.7, ..Pose::REST });
    }
    let mut mo = Motion::default();
    mo.poke(rc);
    let mut lifts = vec![0.0; 4];
    for frame in 1..=84 {
        mo.step(rc, 1. / 60.);
        if [5, 11, 18, 26, 36, 48, 64, 84].contains(&frame) { poses.push(mo.pose()); lifts.push(mo.lift()); }
    }
    for (seconds, x) in [(1.1f32, 0.), (2.7, 0.), (0.2, 1.), (0.2, -1.)] {
        let mut mo = Motion::default();
        mo.hover(true);
        mo.look(rc, x, 0.);
        for _ in 0..40 { mo.step(rc, 1. / 60.); }
        if x != 0. { mo.poke(rc); }
        for _ in 0..(seconds * 60.) as usize { mo.step(rc, 1. / 60.); }
        poses.push(mo.pose()); lifts.push(mo.lift());
    }
    let list: Vec<_> = poses.iter().map(|&p| (id, z, p, 150, false, 3)).collect();
    for (i, p) in r.draw_named(&list).unwrap().iter().enumerate() {
        let n = p.px as usize;
        let cut = (0..n).flat_map(|k| [k, (n - 1) * n + k, k * n, k * n + n - 1]).filter(|&k| p.bgra[k * 4 + 3] > 40).count();
        if cut > 0 { println!("{id}: CUT OFF at the border, picture {} of row {} ({cut} pixels)", i % 4 + 1, i / 4 + 1); }
        let y = (i / 4 * 205 + 45) as f32 - lifts[i] * 150.;
        s.put(p, 632 + i % 4 * 152, y.max(0.) as usize, 1);
    }
    let small = r.draw_named(&[(id, z, Pose::REST, 256, false, 6), (id, z, Pose::REST, 72, true, 8)]).unwrap();
    for side in [0, 620] {
        let mut x = side + 10;
        for px in [128, 64, 48, 32, 24, 20, 16] {
            let p = if px <= 36 { small[1].scaled(px) } else { small[0].scaled(px) };
            s.put(&p, x, 865, 1); x += px as usize + 14;
        }
        s.put(&small[1].scaled(20), side + 440, 865, 8);
    }
    s.save(&out.join(format!("{id}.png")));
}
