//! Lists the files in `emoji/`, so that adding an emoji is adding a file.
use std::{env, fmt::Write, fs, path::Path};

fn main() {
    println!("cargo::rerun-if-changed=emoji");
    println!("cargo::rerun-if-changed=sprites");
    println!("cargo::rerun-if-changed=compiled");
    let on = |name: &str| env::var_os(name).is_some();
    let windows = on("CARGO_CFG_WINDOWS");
    let live = on("CARGO_FEATURE_LIVE");
    // Windows gets compiled shaders; only the tools read the sources there.
    let sources = live && (!windows || on("CARGO_FEATURE_TOOLS"));
    let root = env::var("CARGO_MANIFEST_DIR").unwrap();
    let root = Path::new(&root);
    let mut ids: Vec<String> = fs::read_dir(root.join("emoji"))
        .unwrap()
        .filter_map(|f| f.unwrap().file_name().to_str()?.strip_suffix(".wgsl").map(str::to_owned))
        .collect();
    ids.sort();
    let mut out = String::from("pub(crate) static FILES: &[File] = &[\n");
    for id in ids {
        let file = root.join("emoji").join(format!("{id}.wgsl"));
        let text = fs::read_to_string(&file).unwrap();
        let head: String = text.lines().take_while(|l| l.starts_with("//!")).map(|l| format!("{l}\n")).collect();
        let bytes = |folder: &str, name: String| {
            let path = root.join(folder).join(name);
            if path.exists() { format!("include_bytes!({path:?})") } else { "&[]".to_owned() }
        };
        writeln!(
            out,
            "File {{ id: {id:?}, head: {head:?}, wgsl: {}, compiled: {}, large: {}, small: {} }},",
            if sources { format!("include_str!({file:?})") } else { "\"\"".to_owned() },
            if live && windows { bytes("compiled", format!("{id}.dxbc")) } else { "&[]".to_owned() },
            bytes("sprites", format!("{id}.png")),
            bytes("sprites", format!("{id}.small.png")),
        )
        .unwrap();
    }
    out.push_str("];\n");
    fs::write(Path::new(&env::var("OUT_DIR").unwrap()).join("files.rs"), out).unwrap();
}
