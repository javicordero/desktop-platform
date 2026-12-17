//! Test host: short-lived, no display required.
fn main() {
    if rune_updater::entry("fixture", option_env!("FIXTURE_VERSION").unwrap_or("1.0.0")) {
        return;
    }
    let log = std::path::PathBuf::from(std::env::var_os("HOME").unwrap()).join("started");
    if std::env::var_os("RUNE_UPDATE_BOOT").is_some() && option_env!("CRASH").is_some() {
        std::process::exit(42);
    }
    if option_env!("SKIP_FRAME").is_none() {
        rune_updater::confirm_frame();
    }
    let (tx, rx) = std::sync::mpsc::channel();
    rune_updater::start(move || {
        let _ = tx.send(());
    });
    rx.recv_timeout(std::time::Duration::from_secs(5)).unwrap();
    if std::env::args().nth(1).as_deref() == Some("restart") {
        assert!(rune_updater::restart());
    } else if std::env::args().nth(1).as_deref() == Some("close") {
        rune_updater::on_quit();
    } else {
        std::fs::write(log, option_env!("FIXTURE_VERSION").unwrap_or("1.0.0")).unwrap();
        std::thread::sleep(std::time::Duration::from_millis(300));
    }
}
