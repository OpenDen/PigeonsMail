use std::cell::Cell;
use std::rc::Rc;
use std::time::Duration;

use pigeonmail_app::MainWindow;
use slint::platform::software_renderer::{
    MinimalSoftwareWindow, PremultipliedRgbaColor, RepaintBufferType, TargetPixel,
};
use slint::platform::{Platform, PlatformError, PointerEventButton, WindowAdapter, WindowEvent};
use slint::{ComponentHandle, LogicalPosition, PhysicalSize};

const WIDTH: u32 = 1180;
const HEIGHT: u32 = 730;

struct TestPlatform {
    window: Rc<MinimalSoftwareWindow>,
    time: Rc<Cell<Duration>>,
}

impl Platform for TestPlatform {
    fn create_window_adapter(&self) -> Result<Rc<dyn WindowAdapter>, PlatformError> {
        Ok(self.window.clone())
    }

    fn duration_since_start(&self) -> Duration {
        self.time.get()
    }
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
struct Pixel(u8, u8, u8);

impl TargetPixel for Pixel {
    fn blend(&mut self, color: PremultipliedRgbaColor) {
        let inverse_alpha = 255 - color.alpha as u32;
        self.0 = (color.red as u32 + self.0 as u32 * inverse_alpha / 255).min(255) as u8;
        self.1 = (color.green as u32 + self.1 as u32 * inverse_alpha / 255).min(255) as u8;
        self.2 = (color.blue as u32 + self.2 as u32 * inverse_alpha / 255).min(255) as u8;
    }

    fn from_rgb(red: u8, green: u8, blue: u8) -> Self {
        Self(red, green, blue)
    }
}

fn tooltip_region(window: &MinimalSoftwareWindow, left: u32, right: u32) -> Vec<Pixel> {
    let mut buffer = vec![Pixel::default(); (WIDTH * HEIGHT) as usize];
    window.request_redraw();
    assert!(window.draw_if_needed(|renderer| {
        renderer.render(&mut buffer, WIDTH as usize);
    }));
    (202..215)
        .flat_map(|y| (left..right).map(move |x| (y * WIDTH + x) as usize))
        .map(|index| buffer[index])
        .collect()
}

#[test]
fn toolbar_tooltip_appears_and_does_not_block_clicks() {
    let window = MinimalSoftwareWindow::new(RepaintBufferType::NewBuffer);
    let time = Rc::new(Cell::new(Duration::ZERO));
    slint::platform::set_platform(Box::new(TestPlatform {
        window: window.clone(),
        time: time.clone(),
    }))
    .unwrap();
    let ui = MainWindow::new().unwrap();
    ui.show().unwrap();
    window.set_size(PhysicalSize::new(WIDTH, HEIGHT));
    slint::platform::update_timers_and_animations();
    let before = tooltip_region(&window, 275, 410);

    let position = LogicalPosition::new(266.0, 182.0);
    window.dispatch_event(WindowEvent::PointerMoved { position });
    time.set(Duration::from_secs(1));
    slint::platform::update_timers_and_animations();
    let shown = tooltip_region(&window, 275, 410);
    assert_ne!(before, shown, "hovering should show the grouping tooltip");

    window.dispatch_event(WindowEvent::PointerPressed {
        position,
        button: PointerEventButton::Left,
    });
    window.dispatch_event(WindowEvent::PointerReleased {
        position,
        button: PointerEventButton::Left,
    });
    assert_eq!(ui.get_group_mode(), 1, "tooltip must not intercept clicks");

    window.dispatch_event(WindowEvent::PointerMoved {
        position: LogicalPosition::new(600.0, 400.0),
    });
    assert_eq!(
        before,
        tooltip_region(&window, 275, 410),
        "tooltip should hide on pointer exit"
    );

    let before_disabled = tooltip_region(&window, 480, 550);
    window.dispatch_event(WindowEvent::PointerMoved {
        position: LogicalPosition::new(474.0, 182.0),
    });
    time.set(Duration::from_secs(2));
    slint::platform::update_timers_and_animations();
    assert_ne!(
        before_disabled,
        tooltip_region(&window, 480, 550),
        "disabled actions should still explain themselves on hover"
    );
}
