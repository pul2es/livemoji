//! The graphics card through wgpu.
use std::{collections::HashMap, fmt};

use super::{RenderError, Uniforms};
use crate::Picture;

const FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Bgra8Unorm;
/// Uniforms of one picture must start at a multiple of this.
const SLOT: u64 = 256;

pub struct Card {
    device: wgpu::Device,
    queue: wgpu::Queue,
    bind_layout: wgpu::BindGroupLayout,
    layout: wgpu::PipelineLayout,
    pipelines: HashMap<String, wgpu::RenderPipeline>,
    targets: HashMap<(u32, usize), wgpu::Texture>,
    adapter: String,
}

impl Card {
    pub fn open(software: bool) -> Result<Self, RenderError> {
        let instance = wgpu::Instance::new(wgpu::InstanceDescriptor::new_without_display_handle());
        let adapter = pollster::block_on(instance.request_adapter(&wgpu::RequestAdapterOptions {
            power_preference: wgpu::PowerPreference::LowPower,
            force_fallback_adapter: software,
            ..Default::default()
        }))
        .map_err(|e| RenderError::NoDevice(e.to_string()))?;
        let (device, queue) = pollster::block_on(adapter.request_device(&wgpu::DeviceDescriptor {
            label: Some("livemoji"),
            memory_hints: wgpu::MemoryHints::MemoryUsage,
            ..Default::default()
        }))
        .map_err(|e| RenderError::NoDevice(e.to_string()))?;
        // Errors are caught where they matter; never bring the app down.
        device.on_uncaptured_error(std::sync::Arc::new(|_| {}));
        let bind_layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: None,
            entries: &[wgpu::BindGroupLayoutEntry {
                binding: 0,
                visibility: wgpu::ShaderStages::VERTEX_FRAGMENT,
                ty: wgpu::BindingType::Buffer {
                    ty: wgpu::BufferBindingType::Uniform,
                    has_dynamic_offset: true,
                    min_binding_size: None,
                },
                count: None,
            }],
        });
        let layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: None,
            bind_group_layouts: &[Some(&bind_layout)],
            ..Default::default()
        });
        let info = adapter.get_info();
        Ok(Self {
            device,
            queue,
            bind_layout,
            layout,
            pipelines: HashMap::new(),
            targets: HashMap::new(),
            adapter: format!("{} ({:?})", info.name, info.backend),
        })
    }

    pub fn name(&self) -> &str {
        &self.adapter
    }

    pub fn has(&self, name: &str) -> bool {
        self.pipelines.contains_key(name)
    }

    pub fn compile(&mut self, name: &str, source: &str) -> Result<(), RenderError> {
        let scope = self.device.push_error_scope(wgpu::ErrorFilter::Validation);
        let module = self.device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some(name),
            source: wgpu::ShaderSource::Wgsl(source.into()),
        });
        let pipeline = self.device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some(name),
            layout: Some(&self.layout),
            vertex: wgpu::VertexState {
                module: &module,
                entry_point: Some("vs"),
                compilation_options: Default::default(),
                buffers: &[],
            },
            fragment: Some(wgpu::FragmentState {
                module: &module,
                entry_point: Some("fs"),
                compilation_options: Default::default(),
                targets: &[Some(FORMAT.into())],
            }),
            primitive: Default::default(),
            depth_stencil: None,
            multisample: Default::default(),
            multiview_mask: None,
            cache: None,
        });
        if let Some(e) = pollster::block_on(scope.pop()) {
            return Err(RenderError::Shader(e.to_string()));
        }
        self.pipelines.insert(name.to_owned(), pipeline);
        Ok(())
    }

    pub fn draw(&mut self, list: &[(&str, u32, Uniforms)]) -> Result<Vec<Picture>, RenderError> {
        let lost = |e: &dyn fmt::Display| RenderError::Lost(e.to_string());
        let mut uniforms = Vec::with_capacity(list.len() * SLOT as usize);
        let mut offsets = Vec::with_capacity(list.len());
        let mut total = 0u64;
        for &(_, px, values) in list {
            uniforms.extend(values.iter().flat_map(|v| v.to_le_bytes()));
            uniforms.resize(uniforms.len().next_multiple_of(SLOT as usize), 0);
            offsets.push(total);
            total += (row(px) as u64 * px as u64).next_multiple_of(SLOT);
        }
        let buffer = |size, usage| {
            self.device.create_buffer(&wgpu::BufferDescriptor { label: None, size, usage, mapped_at_creation: false })
        };
        let uniform = buffer(uniforms.len() as u64, wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST);
        let out = buffer(total, wgpu::BufferUsages::MAP_READ | wgpu::BufferUsages::COPY_DST);
        self.queue.write_buffer(&uniform, 0, &uniforms);
        let bind = self.device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: None,
            layout: &self.bind_layout,
            entries: &[wgpu::BindGroupEntry {
                binding: 0,
                resource: wgpu::BindingResource::Buffer(wgpu::BufferBinding {
                    buffer: &uniform,
                    offset: 0,
                    size: std::num::NonZeroU64::new(64),
                }),
            }],
        });
        // Sizes come and go when the app zooms; do not keep them all.
        if self.targets.len() > 32 {
            self.targets.clear();
        }
        let mut encoder = self.device.create_command_encoder(&Default::default());
        for (i, &(name, px, _)) in list.iter().enumerate() {
            let size = wgpu::Extent3d { width: px, height: px, depth_or_array_layers: 1 };
            let target = self.targets.entry((px, i)).or_insert_with(|| {
                self.device.create_texture(&wgpu::TextureDescriptor {
                    label: None,
                    size,
                    mip_level_count: 1,
                    sample_count: 1,
                    dimension: wgpu::TextureDimension::D2,
                    format: FORMAT,
                    usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::COPY_SRC,
                    view_formats: &[],
                })
            });
            let view = target.create_view(&Default::default());
            {
                let mut pass = encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                    label: None,
                    color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                        view: &view,
                        depth_slice: None,
                        resolve_target: None,
                        ops: wgpu::Operations {
                            load: wgpu::LoadOp::Clear(wgpu::Color::TRANSPARENT),
                            store: wgpu::StoreOp::Store,
                        },
                    })],
                    ..Default::default()
                });
                pass.set_pipeline(&self.pipelines[name]);
                pass.set_bind_group(0, &bind, &[i as u32 * SLOT as u32]);
                pass.draw(0..3, 0..1);
            }
            encoder.copy_texture_to_buffer(
                target.as_image_copy(),
                wgpu::TexelCopyBufferInfo {
                    buffer: &out,
                    layout: wgpu::TexelCopyBufferLayout {
                        offset: offsets[i],
                        bytes_per_row: Some(row(px)),
                        rows_per_image: None,
                    },
                },
                size,
            );
        }
        self.queue.submit([encoder.finish()]);
        let (tell, told) = std::sync::mpsc::channel();
        out.slice(..).map_async(wgpu::MapMode::Read, move |r| {
            let _ = tell.send(r);
        });
        self.device.poll(wgpu::PollType::wait_indefinitely()).map_err(|e| lost(&e))?;
        told.recv().map_err(|e| lost(&e))?.map_err(|e| lost(&e))?;
        let data = out.slice(..).get_mapped_range().map_err(|e| lost(&e))?;
        Ok(list
            .iter()
            .zip(&offsets)
            .map(|(&(_, px, _), &at)| {
                let rows = data[at as usize..].chunks(row(px) as usize).take(px as usize);
                Picture { px, bgra: rows.flat_map(|r| &r[..px as usize * 4]).copied().collect() }
            })
            .collect())
    }
}

/// Bytes in a row of a picture inside a buffer.
fn row(px: u32) -> u32 {
    (px * 4).next_multiple_of(wgpu::COPY_BYTES_PER_ROW_ALIGNMENT)
}
