//! The graphics card through Direct3D 11. It draws small pictures and nothing
//! else, so the plain old interface does, and it is far lighter than Direct3D 12.
use std::{collections::HashMap, fmt, io::Read};

use flate2::read::ZlibDecoder;
use windows::{
    Win32::{
        Foundation::HMODULE,
        Graphics::{
            Direct3D::{
                D3D_DRIVER_TYPE_UNKNOWN, D3D_DRIVER_TYPE_WARP, D3D_FEATURE_LEVEL_11_0,
                D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST,
            },
            Direct3D11::*,
            Dxgi::{
                Common::{DXGI_FORMAT_B8G8R8A8_UNORM, DXGI_SAMPLE_DESC},
                CreateDXGIFactory1, DXGI_GPU_PREFERENCE_MINIMUM_POWER, IDXGIAdapter, IDXGIAdapter1, IDXGIDevice,
                IDXGIFactory1, IDXGIFactory6,
            },
        },
    },
    core::Interface,
};

use super::{RenderError, Uniforms};
use crate::Picture;

pub struct Card {
    device: ID3D11Device,
    context: ID3D11DeviceContext,
    uniforms: ID3D11Buffer,
    shaders: HashMap<String, (ID3D11VertexShader, ID3D11PixelShader)>,
    /// By size and place in the list: where it is drawn, and where it is read.
    targets: HashMap<(u32, usize), Target>,
    name: String,
}

struct Target {
    drawn: ID3D11Texture2D,
    view: ID3D11RenderTargetView,
    read: ID3D11Texture2D,
}

fn none(e: impl fmt::Display) -> RenderError {
    RenderError::NoDevice(e.to_string())
}
fn lost(e: impl fmt::Display) -> RenderError {
    RenderError::Lost(e.to_string())
}

/// The adapter that needs the least power, if the system can tell.
fn thrifty() -> Option<IDXGIAdapter> {
    // SAFETY: plain calls without pointers of ours.
    unsafe {
        let factory: IDXGIFactory1 = CreateDXGIFactory1().ok()?;
        let adapter: IDXGIAdapter1 = match factory.cast::<IDXGIFactory6>() {
            Ok(f) => f.EnumAdapterByGpuPreference(0, DXGI_GPU_PREFERENCE_MINIMUM_POWER).ok()?,
            Err(_) => factory.EnumAdapters1(0).ok()?,
        };
        adapter.cast().ok()
    }
}

impl Card {
    pub fn open(software: bool) -> Result<Self, RenderError> {
        let adapter = if software { None } else { Some(thrifty().ok_or_else(|| none("no adapter"))?) };
        let kind = if software { D3D_DRIVER_TYPE_WARP } else { D3D_DRIVER_TYPE_UNKNOWN };
        // One thread uses it, and never for much: no threads of the driver needed.
        let flags = D3D11_CREATE_DEVICE_SINGLETHREADED | D3D11_CREATE_DEVICE_PREVENT_INTERNAL_THREADING_OPTIMIZATIONS;
        let (mut device, mut context) = (None, None);
        // SAFETY: the out pointers live through the calls, and the buffer is described rightly.
        unsafe {
            D3D11CreateDevice(
                adapter.as_ref(),
                kind,
                HMODULE::default(),
                flags,
                Some(&[D3D_FEATURE_LEVEL_11_0]),
                D3D11_SDK_VERSION,
                Some(&mut device),
                None,
                Some(&mut context),
            )
            .map_err(none)?;
            let (device, context) = (device.ok_or_else(|| none("no device"))?, context.ok_or_else(|| none("no context"))?);
            let info = device.cast::<IDXGIDevice>().and_then(|d| d.GetAdapter()).and_then(|a| a.GetDesc()).map_err(none)?;
            let name = String::from_utf16_lossy(&info.Description);
            let mut uniforms = None;
            let desc = D3D11_BUFFER_DESC {
                ByteWidth: size_of::<Uniforms>() as u32,
                Usage: D3D11_USAGE_DEFAULT,
                BindFlags: D3D11_BIND_CONSTANT_BUFFER.0 as u32,
                ..Default::default()
            };
            device.CreateBuffer(&desc, None, Some(&mut uniforms)).map_err(none)?;
            // Both sides of the one triangle count.
            let mut sides = None;
            let desc = D3D11_RASTERIZER_DESC {
                FillMode: D3D11_FILL_SOLID,
                CullMode: D3D11_CULL_NONE,
                DepthClipEnable: true.into(),
                ..Default::default()
            };
            device.CreateRasterizerState(&desc, Some(&mut sides)).map_err(none)?;
            context.RSSetState(sides.as_ref());
            Ok(Self {
                uniforms: uniforms.ok_or_else(|| none("no buffer"))?,
                device,
                context,
                shaders: HashMap::new(),
                targets: HashMap::new(),
                name: format!("{} (Direct3D 11)", name.trim_end_matches('\0')),
            })
        }
    }

    pub fn name(&self) -> &str {
        &self.name
    }

    pub fn has(&self, name: &str) -> bool {
        self.shaders.contains_key(name)
    }

    /// Takes a file of `compiled/`: a stamp of the source, and packed the length
    /// of the vertex shader and both shaders.
    pub fn load(&mut self, name: &str, file: &[u8]) -> Result<(), RenderError> {
        let bad = |m: &dyn fmt::Display| RenderError::Shader(m.to_string());
        let mut code = Vec::new();
        let _ = ZlibDecoder::new(file.get(8..).unwrap_or_default()).read_to_end(&mut code);
        let parts = code.split_first_chunk().and_then(|(n, code)| code.split_at_checked(u32::from_le_bytes(*n) as usize));
        let (vs, ps) = parts.ok_or_else(|| bad(&"not compiled, run `bake`"))?;
        let (mut v, mut p) = (None, None);
        // SAFETY: Direct3D checks the shaders by their own checksum.
        unsafe {
            self.device.CreateVertexShader(vs, None, Some(&mut v)).map_err(|e| bad(&e))?;
            self.device.CreatePixelShader(ps, None, Some(&mut p)).map_err(|e| bad(&e))?;
        }
        let (Some(v), Some(p)) = (v, p) else { return Err(bad(&"no shader")) };
        self.shaders.insert(name.to_owned(), (v, p));
        Ok(())
    }

    fn target(&self, px: u32) -> windows::core::Result<Target> {
        let texture = |usage, bind: D3D11_BIND_FLAG, cpu: D3D11_CPU_ACCESS_FLAG| {
            let desc = D3D11_TEXTURE2D_DESC {
                Width: px,
                Height: px,
                MipLevels: 1,
                ArraySize: 1,
                Format: DXGI_FORMAT_B8G8R8A8_UNORM,
                SampleDesc: DXGI_SAMPLE_DESC { Count: 1, Quality: 0 },
                Usage: usage,
                BindFlags: bind.0 as u32,
                CPUAccessFlags: cpu.0 as u32,
                MiscFlags: 0,
            };
            let mut t = None;
            // SAFETY: the description and the out pointer live through the call.
            unsafe { self.device.CreateTexture2D(&desc, None, Some(&mut t))? };
            t.ok_or_else(windows::core::Error::empty)
        };
        let drawn = texture(D3D11_USAGE_DEFAULT, D3D11_BIND_RENDER_TARGET, Default::default())?;
        let read = texture(D3D11_USAGE_STAGING, Default::default(), D3D11_CPU_ACCESS_READ)?;
        let mut view = None;
        // SAFETY: as above.
        unsafe { self.device.CreateRenderTargetView(&drawn, None, Some(&mut view))? };
        Ok(Target { drawn, read, view: view.ok_or_else(windows::core::Error::empty)? })
    }

    pub fn draw(&mut self, list: &[(&str, u32, Uniforms)]) -> Result<Vec<Picture>, RenderError> {
        // Sizes come and go when the app zooms; do not keep them all.
        if self.targets.len() > 32 {
            self.targets.clear();
        }
        let c = &self.context;
        for (i, &(name, px, ref values)) in list.iter().enumerate() {
            if !self.targets.contains_key(&(px, i)) {
                let t = self.target(px).map_err(lost)?;
                self.targets.insert((px, i), t);
            }
            let t = &self.targets[&(px, i)];
            let (vs, ps) = &self.shaders[name];
            let port = D3D11_VIEWPORT { Width: px as f32, Height: px as f32, MaxDepth: 1.0, ..Default::default() };
            // SAFETY: everything passed was made by this device; the buffer has the size of the values.
            unsafe {
                c.UpdateSubresource(&self.uniforms, 0, None, values.as_ptr().cast(), 0, 0);
                c.IASetPrimitiveTopology(D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
                c.VSSetShader(vs, None);
                c.PSSetShader(ps, None);
                let uniforms = [Some(self.uniforms.clone())];
                c.VSSetConstantBuffers(0, Some(&uniforms));
                c.PSSetConstantBuffers(0, Some(&uniforms));
                c.RSSetViewports(Some(&[port]));
                c.OMSetRenderTargets(Some(&[Some(t.view.clone())]), None);
                c.Draw(3, 0);
                c.CopyResource(&t.read, &t.drawn);
            }
        }
        // SAFETY: a mapped picture has `px` rows of `RowPitch` bytes until it is unmapped.
        unsafe {
            c.Flush();
            list.iter()
                .enumerate()
                .map(|(i, &(_, px, _))| {
                    let t = &self.targets[&(px, i)];
                    let mut map = D3D11_MAPPED_SUBRESOURCE::default();
                    c.Map(&t.read, 0, D3D11_MAP_READ, 0, Some(&mut map)).map_err(lost)?;
                    let (px, wide) = (px as usize, px as usize * 4);
                    let mut bgra = Vec::with_capacity(px * wide);
                    for y in 0..px {
                        let row = map.pData.cast::<u8>().add(y * map.RowPitch as usize);
                        bgra.extend_from_slice(std::slice::from_raw_parts(row, wide));
                    }
                    c.Unmap(&t.read, 0);
                    Ok(Picture { px: px as u32, bgra })
                })
                .collect()
        }
    }
}
