# Margin

**A calmer way to read Markdown on macOS.**

Margin is a native Markdown reader and editor for macOS. It opens documents in a focused reading view, with an editor ready whenever you need it.

![Margin reading view](screenshots/reading-view.png)
*Reading view*

## Read, then write

**Focus on reading.** The preview-first interface keeps your document in view.

**Write alongside the preview.** Reveal the native editor for side-by-side editing and a live preview.

**Render Markdown natively.** Margin uses Swift Markdown to parse documents, with rendering for lists, quotes, tables, code and more.

![Margin editor and live preview](screenshots/editor-preview.png)
*Editor and live preview*

## Build and run

You will need a Mac and Xcode. Xcode resolves the Swift Markdown dependency through Swift Package Manager. The project currently targets macOS 27.3.

**1. Get the source.** Clone or download this repository.

**2. Open the project.** Open `Margin.xcodeproj` in Xcode and let the package resolve.

**3. Run.** Select the `README Reader` scheme and My Mac, then run the app.

## Current limitations

Margin is still evolving. Images are not displayed in the preview, and raw HTML is shown literally. Rendering coverage is not yet complete.

## License

Margin is available under the [MIT license](LICENSE).
