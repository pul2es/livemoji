//! Emoji inside a text.
use std::{
    ops::{DerefMut as _, Range},
    sync::Arc,
};

use gpui::{
    AnyElement, App, AvailableSpace, Bounds, Element, ElementId, GlobalElementId, HighlightStyle, Hsla,
    InspectorElementId, IntoElement, LayoutId, LineLayout, Pixels, ShapedLine, SharedString, Style, TextAlign, TextRun,
    TruncateFrom, Window, fill, point, px, size,
};

use super::livemoji;
use crate::Emoji;

/// The same line without the glyphs at these places in its text. They keep
/// their room.
pub fn hide(line: &LineLayout, places: &[Range<usize>]) -> LineLayout {
    let mut runs = line.runs.clone();
    for glyph in runs.iter_mut().flat_map(|run| &mut run.glyphs) {
        if places.iter().any(|place| place.contains(&glyph.index)) {
            // Far out of any window. Only the painting looks at it.
            glyph.position.y = px(1e6);
        }
    }
    LineLayout { runs, ..*line }
}

/// Where an emoji goes in a line of text: the room of its character begins at
/// `x` and is `room` wide, and the letters stand on `baseline`.
pub fn place(x: Pixels, room: Pixels, baseline: Pixels, font_size: Pixels) -> Bounds<Pixels> {
    // Its middle is that of the capital letters.
    let side = (font_size * 1.2).min(room.max(font_size));
    let middle = point(x + room / 2., baseline - font_size * 0.35);
    Bounds::new(middle - point(side / 2., side / 2.), size(side, side))
}

/// One line of text whose emoji are those of this library. It is as wide as
/// the text and ends in `…` where there is no room for all of it. Two of them
/// need different ids around them.
pub fn emoji_text(text: impl Into<SharedString>) -> EmojiText {
    EmojiText { text: text.into(), highlights: Vec::new(), marks: None, still: false, shown: Default::default() }
}

/// The element made by [`emoji_text`].
pub struct EmojiText {
    text: SharedString,
    highlights: Vec<(Range<usize>, HighlightStyle)>,
    marks: Option<Hsla>,
    still: bool,
    shown: Vec<AnyElement>,
}

impl EmojiText {
    /// Shows parts of the text in another way. They stand in their order.
    pub fn highlights(mut self, highlights: impl IntoIterator<Item = (Range<usize>, HighlightStyle)>) -> Self {
        self.highlights = highlights.into_iter().collect();
        self
    }

    /// Puts rounded marks behind the highlighted parts.
    pub fn marks(mut self, colour: impl Into<Hsla>) -> Self {
        self.marks = Some(colour.into());
        self
    }

    /// Its emoji do not move and take no notice of the mouse.
    pub fn still(mut self, still: bool) -> Self {
        self.still = still;
        self
    }
}

impl IntoElement for EmojiText {
    type Element = Self;
    fn into_element(self) -> Self {
        self
    }
}

/// How the text looks, from the elements around it.
pub struct Look {
    runs: Vec<TextRun>,
    font_size: Pixels,
    line_height: Pixels,
    whole: Pixels,
}

impl Element for EmojiText {
    type RequestLayoutState = Look;
    type PrepaintState = ShapedLine;

    fn id(&self) -> Option<ElementId> {
        None
    }

    fn source_location(&self) -> Option<&'static std::panic::Location<'static>> {
        None
    }

    fn request_layout(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        window: &mut Window,
        _: &mut App,
    ) -> (LayoutId, Look) {
        if self.text.contains('\n') {
            self.text = self.text.replace('\n', " ").into();
        }
        let style = window.text_style();
        let font_size = style.font_size.to_pixels(window.rem_size());
        let line_height = window.pixel_snap(style.line_height.to_pixels(font_size.into(), window.rem_size()));
        let mut runs = Vec::new();
        let mut at = 0;
        for (range, highlight) in &self.highlights {
            if range.start > at {
                runs.push(style.to_run(range.start - at));
            }
            runs.push(style.clone().highlight(*highlight).to_run(range.len()));
            at = range.end;
        }
        if at < self.text.len() {
            runs.push(style.to_run(self.text.len() - at));
        }
        let whole = window.text_system().shape_line(self.text.clone(), font_size, &runs, None).width.ceil();
        let layout = window.request_measured_layout(Style::default(), move |known, available, _, _| {
            let width = known.width.unwrap_or(match available.width {
                AvailableSpace::Definite(room) => whole.min(room),
                _ => whole,
            });
            size(width, known.height.unwrap_or(line_height))
        });
        (layout, Look { runs, font_size, line_height, whole })
    }

    fn prepaint(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        bounds: Bounds<Pixels>,
        look: &mut Look,
        window: &mut Window,
        cx: &mut App,
    ) -> ShapedLine {
        let (mut text, mut runs) = (self.text.clone(), look.runs.clone());
        if look.whole > bounds.size.width + px(0.5) {
            let mut wrapper = cx.text_system().line_wrapper(window.text_style().font(), look.font_size);
            let cut = wrapper.truncate_line(text, bounds.size.width, "…", &look.runs, TruncateFrom::End);
            (text, runs) = (cut.0, cut.1.into_owned());
        }
        let mut line = window.text_system().shape_line(text.clone(), look.font_size, &runs, None);
        let found = Emoji::find(&text);
        let places: Vec<_> = found.iter().map(|(place, _)| place.clone()).collect();
        let layout = hide(&line, &places);
        let baseline = bounds.top() + (look.line_height - layout.ascent - layout.descent) / 2. + layout.ascent;
        self.shown.clear();
        for (nth, (range, emoji)) in found.into_iter().enumerate() {
            let x = layout.x_for_index(range.start);
            let room = layout.x_for_index(range.end) - x;
            let at = place(bounds.left() + x, room, baseline, look.font_size);
            let mut element = livemoji(("in-text", nth), emoji).size(at.size.width).still(self.still).into_any_element();
            element.prepaint_as_root(at.origin, at.size.map(AvailableSpace::Definite), window, cx);
            self.shown.push(element);
        }
        *line.deref_mut() = Arc::new(layout);
        line
    }

    fn paint(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        bounds: Bounds<Pixels>,
        look: &mut Look,
        line: &mut ShapedLine,
        window: &mut Window,
        cx: &mut App,
    ) {
        if let Some(colour) = self.marks {
            // Nothing is there for letters that did not fit.
            let cut = line.text != self.text;
            let end = line.text.len() - if cut { "…".len() } else { 0 };
            for (range, _) in self.highlights.iter().filter(|(range, _)| range.start < end) {
                let left = bounds.left() + line.x_for_index(range.start);
                let right = bounds.left() + line.x_for_index(range.end.min(end));
                let height = look.line_height;
                let mark = Bounds::from_corners(
                    point(left - px(1.), bounds.top() + height * 0.06),
                    point(right + px(1.), bounds.top() + height * 0.94),
                );
                window.paint_quad(fill(mark, colour).corner_radii(px(3.5)));
            }
        }
        for element in &mut self.shown {
            element.paint(window, cx);
        }
        let _ = line.paint(bounds.origin, look.line_height, TextAlign::Left, None, window, cx);
    }
}
