//! Draws the still pictures in `sprites/`, and on Windows compiles the shaders
//! into `compiled/`. Run it after changing a shader:
//! `cargo run --release --example bake --features tools [id...]`
use livemoji::{Emoji, Pose, Renderer, assemble};

fn main() {
    let only: Vec<String> = std::env::args().skip(1).collect();
    let mut r = Renderer::new().expect("a graphics card");
    let root = env!("CARGO_MANIFEST_DIR");
    let dir = format!("{root}/sprites");
    std::fs::create_dir_all(format!("{root}/compiled")).unwrap();
    let shared = |n: &str| std::fs::read_to_string(format!("{root}/shaders/{n}.wgsl")).unwrap();
    for e in Emoji::all().iter().filter(|e| only.is_empty() || only.iter().any(|o| o == e.id)) {
        let own = std::fs::read_to_string(format!("{root}/emoji/{}.wgsl", e.id)).unwrap();
        let source = assemble(&shared("common"), &shared("face"), &shared("march"), &own, e.recipe.kind);
        r.compile(e.id, &source).unwrap_or_else(|err| panic!("{}: {err}", e.id));
        #[cfg(windows)]
        std::fs::write(format!("{root}/compiled/{}.dxbc", e.id), livemoji::compiled(&source).unwrap()).unwrap();
        let z = e.recipe.zoom;
        // The small one is drawn larger than it is shown, so that it scales down cleanly.
        let list = [(e.id, z, Pose::REST, 256, false, 6), (e.id, z, Pose::REST, 72, true, 8)];
        let pictures = r.draw_named(&list).unwrap();
        for (p, end) in pictures.iter().zip(["", ".small"]) {
            let file = std::fs::File::create(format!("{dir}/{}{end}.png", e.id)).unwrap();
            let mut enc = png::Encoder::new(file, p.px, p.px);
            enc.set_color(png::ColorType::Rgba);
            enc.set_compression(png::Compression::High);
            let rgba: Vec<u8> = p.bgra.chunks_exact(4).flat_map(|c| [c[2], c[1], c[0], c[3]]).collect();
            enc.write_header().unwrap().write_image_data(&rgba).unwrap();
        }
        println!("{}", e.id);
    }
}
