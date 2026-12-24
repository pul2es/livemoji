//! From WGSL to what Direct3D 11 takes. Only the tools need it; the result
//! ships in `compiled/`.
use std::io::Write;

use flate2::{Compression, write::ZlibEncoder};
use naga::{
    back::hlsl,
    valid::{Capabilities, ValidationFlags, Validator},
};
use windows::{
    Win32::Graphics::Direct3D::{
        Fxc::{
            D3DCOMPILE_OPTIMIZATION_LEVEL3, D3DCOMPILER_STRIP_DEBUG_INFO, D3DCOMPILER_STRIP_REFLECTION_DATA,
            D3DCompile, D3DStripShader,
        },
        ID3DBlob,
    },
    core::PCSTR,
};

use super::RenderError;

/// A number for the source, to tell when `compiled/` is out of date.
fn stamp(source: &str) -> [u8; 8] {
    // FNV-1a. Line ends may differ between checkouts.
    let bytes = source.bytes().filter(|&b| b != b'\r');
    bytes.fold(0xcbf29ce484222325u64, |h, b| (h ^ b as u64).wrapping_mul(0x100000001b3)).to_le_bytes()
}

#[cfg(test)]
pub fn fresh(file: &[u8], source: &str) -> bool {
    file.starts_with(&stamp(source))
}

pub fn translate(source: &str) -> Result<Vec<u8>, RenderError> {
    let bad = |m: String| RenderError::Shader(m);
    let module = naga::front::wgsl::parse_str(source).map_err(|e| bad(e.emit_to_string(source)))?;
    let info = Validator::new(ValidationFlags::all(), Capabilities::empty())
        .validate(&module)
        .map_err(|e| bad(e.emit_to_string(source)))?;
    let options = hlsl::Options { shader_model: hlsl::ShaderModel::V5_0, ..Default::default() };
    let mut text = String::new();
    let pipeline = hlsl::PipelineOptions::default();
    let names = hlsl::Writer::new(&mut text, &options, &pipeline)
        .write(&module, &info, None)
        .map_err(|e| bad(e.to_string()))?
        .entry_point_names;
    let mut file = ZlibEncoder::new(stamp(source).to_vec(), Compression::best());
    let packed = |e: std::io::Error| bad(e.to_string());
    for (entry, name) in module.entry_points.iter().zip(names) {
        let name = name.map_err(|e| bad(e.to_string()))?;
        let vertex = entry.stage == naga::ShaderStage::Vertex;
        let code = fxc(&text, &name, if vertex { c"vs_5_0" } else { c"ps_5_0" }).map_err(bad)?;
        if vertex {
            file.write_all(&(code.len() as u32).to_le_bytes()).map_err(packed)?;
        }
        file.write_all(&code).map_err(packed)?;
    }
    file.finish().map_err(packed)
}

fn fxc(text: &str, entry: &str, model: &std::ffi::CStr) -> Result<Vec<u8>, String> {
    let entry = std::ffi::CString::new(entry).map_err(|e| e.to_string())?;
    let (mut code, mut words) = (None::<ID3DBlob>, None::<ID3DBlob>);
    // SAFETY: a blob is as long as it says, and lives until it is dropped here.
    unsafe {
        let bytes = |b: &ID3DBlob| std::slice::from_raw_parts(b.GetBufferPointer().cast::<u8>(), b.GetBufferSize()).to_vec();
        let done = D3DCompile(
            text.as_ptr().cast(),
            text.len(),
            PCSTR::null(),
            None,
            None,
            PCSTR(entry.as_ptr().cast()),
            PCSTR(model.as_ptr().cast()),
            D3DCOMPILE_OPTIMIZATION_LEVEL3,
            0,
            &mut code,
            Some(&mut words),
        );
        done.map_err(|e| words.as_ref().map_or(e.to_string(), |w| String::from_utf8_lossy(&bytes(w)).into_owned()))?;
        let code = code.ok_or("no code")?;
        let strip = (D3DCOMPILER_STRIP_DEBUG_INFO.0 | D3DCOMPILER_STRIP_REFLECTION_DATA.0) as u32;
        let slim = D3DStripShader(code.GetBufferPointer(), code.GetBufferSize(), strip).map_err(|e| e.to_string())?;
        Ok(bytes(&slim))
    }
}
