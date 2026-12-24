//! All emoji in one window: `cargo run --release --example gallery --features gpui`
use gpui::{prelude::*, *};
use livemoji::{Emoji, gpui::livemoji};

struct Gallery {
    dark: bool,
    picked: usize,
}

impl Render for Gallery {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let (ground, ink, mute, line, hover) = if self.dark {
            (rgb(0x1b1a19), rgb(0xece9e4), rgb(0x98928a), rgb(0x302e2c), rgb(0x262423))
        } else {
            (rgb(0xffffff), rgb(0x2b2926), rgb(0x7d7871), rgb(0xe9e6e1), rgb(0xf4f2ef))
        };
        let picked = &Emoji::all()[self.picked];
        div()
            .size_full()
            .flex()
            .bg(ground)
            .text_color(ink)
            .text_sm()
            .child(
                div().id("list").w(px(200.)).h_full().overflow_y_scroll().border_r_1().border_color(line).p_2().children(
                    Emoji::all().iter().enumerate().map(|(i, e)| {
                        div()
                            .id(i)
                            .flex()
                            .items_center()
                            .gap_2()
                            .px_2()
                            .h(px(28.))
                            .rounded_md()
                            .hover(|s| s.bg(hover))
                            .when(i == self.picked, |d| d.bg(hover))
                            .on_click(cx.listener(move |t, _, _, cx| {
                                t.picked = i;
                                cx.notify();
                            }))
                            .child(livemoji("icon", e))
                            .child(SharedString::from(e.recipe.name.as_str()))
                    }),
                ),
            )
            .child(
                div()
                    .flex_1()
                    .h_full()
                    .flex()
                    .flex_col()
                    .items_center()
                    .p_6()
                    .gap_3()
                    .child(div().pt_4().child(livemoji("large", picked).size(px(220.))))
                    .child(div().text_xl().child(SharedString::from(picked.recipe.name.as_str())))
                    .child(div().id("tiles").flex_1().min_h_0().overflow_y_scroll().flex().flex_wrap().justify_center().content_start().gap(px(8.)).pt_2().children(
                        Emoji::all().iter().enumerate().map(|(i, e)| livemoji(("tile", i), e).size(px(36.))),
                    ))
                    .child(
                        div()
                            .id("ground")
                            .text_color(mute)
                            .cursor_pointer()
                            .hover(|s| s.text_color(ink))
                            .on_click(cx.listener(|t, _, _, cx| {
                                t.dark = !t.dark;
                                cx.notify();
                            }))
                            .child(if self.dark { "Light" } else { "Dark" }),
                    ),
            )
    }
}

fn main() {
    let dark = std::env::args().any(|a| a == "--dark");
    gpui_platform::application().run(move |cx| {
        let bounds = Bounds::centered(None, size(px(1240.), px(860.)), cx);
        let options = WindowOptions { window_bounds: Some(WindowBounds::Windowed(bounds)), ..Default::default() };
        cx.open_window(options, |_, cx| cx.new(|_| Gallery { dark, picked: Emoji::all().iter().position(|e| e.id == "globe").unwrap() })).unwrap();
        cx.on_window_closed(|cx, _| cx.quit()).detach();
        cx.activate(true);
    });
}
