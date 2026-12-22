# Image Gallery

An offline-first image gallery for iOS, built with SwiftUI, async/await and Core Data.
Images load as you scroll, are saved on the device and stay available without a network connection.

<img src="docs/screenshot.png" width="300" alt="Image Gallery screenshot">

## Features

- Infinite scroll in a `LazyVGrid`: the next image loads when the last one appears, up to 100 images
- Downloads with `async/await` and `URLSession`
- Offline-first: on the next launch the gallery is restored from local storage
- A placeholder is shown if an image file can't be read

## Architecture

MVVM with a small persistence layer:

```
GalleryView ──▶ GalleryViewModel (@MainActor)
                   │            │
                   ▼            ▼
              ImageLoader   ImageCacheProtocol
              (network)            │
                                   ▼
                          CoreDataImageCache
                           │              │
                           ▼              ▼
                      Core Data       FileManager
                   (id, date, name)   (image files)
```

| Layer | Responsibility |
|---|---|
| `GalleryView`, `PhotoCellView` | SwiftUI views; know only the domain model `Photo` |
| `GalleryViewModel` | Loading and pagination state on the main actor |
| `ImageLoader` | Downloads and decodes an image |
| `ImageCacheProtocol` / `CoreDataImageCache` | Saves and loads photos; injected into the view model |
| `CoreDataStack` | `NSPersistentContainer` setup |

## Design decisions

The project was reworked after a code review by a senior iOS developer:

- **Image bytes live on disk, not in Core Data.** Core Data stores only the id, creation date and file name; the image itself is written to the app's Documents folder with `FileManager`. This keeps the database small and fast.
- **Domain model.** Core Data entities are mapped to a plain `Photo` struct, so views never touch `NSManagedObject`.
- **Dependency injection.** The cache is passed into the view model through a protocol, so it can be replaced with a fake.
- **Error handling.** Core Data and file operations use `do/try/catch` instead of `try?`, so failures are not silently ignored.

## Next steps

- Put `ImageLoader` behind a protocol and add unit tests for `GalleryViewModel`
- Show loading and error states in the UI instead of logging to the console
- Load images in pages rather than one at a time

## Requirements

Xcode 26, iOS 26.2+. Images come from [Lorem Picsum](https://picsum.photos).
