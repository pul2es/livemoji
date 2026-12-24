//! The still pictures.
use crate::Emoji;

/// A square picture: straight alpha, four bytes a pixel in the order blue,
/// green, red, alpha.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Picture {
    /// Its width and height.
    pub px: u32,
    /// `px * px * 4` bytes.
    pub bgra: Vec<u8>,
}

/// Up to this size in pixels the simpler drawing for small sizes is used.
pub(crate) const SMALL: u32 = 36;

impl Emoji {
    /// The still picture, `px` pixels wide. Scaling takes well under a
    /// millisecond at the sizes of text, but keep the result.
    pub fn picture(&self, px: u32) -> Picture {
        let px = px.clamp(1, 1024);
        let bytes = if px <= SMALL { self.small } else { self.large };
        match decode(bytes) {
            Some(p) => p.scaled(px),
            None => Picture { px, bgra: vec![0; (px * px * 4) as usize] },
        }
    }
}

fn decode(bytes: &[u8]) -> Option<Picture> {
    let mut reader = png::Decoder::new(std::io::Cursor::new(bytes)).read_info().ok()?;
    let mut data = vec![0; reader.output_buffer_size()?];
    let info = reader.next_frame(&mut data).ok()?;
    if info.color_type != png::ColorType::Rgba || info.width != info.height {
        return None;
    }
    data.truncate(info.buffer_size());
    data.chunks_exact_mut(4).for_each(|p| p.swap(0, 2));
    Some(Picture { px: info.width, bgra: data })
}

impl Picture {
    /// Resizes by area when shrinking and by blending when growing.
    pub fn scaled(&self, px: u32) -> Picture {
        if px == self.px {
            return self.clone();
        }
        let weights = weights(self.px, px);
        // Colour counts by its alpha, or the edge would pick up the colour of nothing.
        let src: Vec<[f32; 4]> = self
            .bgra
            .chunks_exact(4)
            .map(|p| {
                let a = p[3] as f32 / 255.0;
                [p[0] as f32 * a, p[1] as f32 * a, p[2] as f32 * a, p[3] as f32]
            })
            .collect();
        let (from, to) = (self.px as usize, px as usize);
        let mix = |at: &dyn Fn(usize) -> [f32; 4], w: &(usize, Vec<f32>)| {
            let mut sum = [0.0f32; 4];
            for (i, k) in w.1.iter().enumerate() {
                let p = at(w.0 + i);
                for c in 0..4 {
                    sum[c] += p[c] * k;
                }
            }
            sum
        };
        let mut wide = Vec::with_capacity(to * from);
        for y in 0..from {
            for w in &weights {
                wide.push(mix(&|x| src[y * from + x], w));
            }
        }
        let mut bgra = Vec::with_capacity(to * to * 4);
        for w in &weights {
            for x in 0..to {
                let p = mix(&|y| wide[y * to + x], w);
                let a = (p[3] / 255.0).max(1e-6);
                for c in [p[0] / a, p[1] / a, p[2] / a, p[3]] {
                    bgra.push(c.round().clamp(0.0, 255.0) as u8);
                }
            }
        }
        Picture { px, bgra }
    }
}

/// For each target pixel: the first source pixel and the share of each.
fn weights(from: u32, to: u32) -> Vec<(usize, Vec<f32>)> {
    let step = from as f32 / to as f32;
    let reach = step.max(1.0);
    (0..to)
        .map(|i| {
            let mid = (i as f32 + 0.5) * step - 0.5;
            let first = (mid - reach).ceil().max(0.0) as usize;
            let last = ((mid + reach).floor() as usize).min(from as usize - 1);
            let mut w: Vec<f32> =
                (first..=last).map(|s| (1.0 - (s as f32 - mid).abs() / reach).max(0.0)).collect();
            let sum: f32 = w.iter().sum();
            w.iter_mut().for_each(|k| *k /= sum);
            (first, w)
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn scaling_keeps_colour_at_the_edge() {
        // One red pixel beside clear black ones stays pure red.
        let mut bgra = vec![0; 4 * 4 * 4];
        bgra[..4].copy_from_slice(&[0, 0, 255, 255]);
        let small = Picture { px: 4, bgra }.scaled(2);
        assert_eq!(&small.bgra[..3], &[0, 0, 255]);
        assert!(small.bgra[3] > 0 && small.bgra[3] < 255);
        assert_eq!(small.scaled(7).bgra.len(), 7 * 7 * 4);
    }
}
