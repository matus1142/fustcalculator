# Rust FFI Calculator - Build Instructions

## Overview
This project demonstrates how to create a Rust library with FFI (Foreign Function Interface) and use it in a Flutter app for Android and Linux.

## Project Structure
```
calculator_project/
├── rust_lib/
│   ├── Cargo.toml
│   └── src/
│       └── lib.rs
└── flutter_app/
    ├── lib/
    │   └── main.dart
    └── android/
        └── app/
            └── src/
                └── main/
                    └── jniLibs/
```

## Step 1: Build Rust Library

### Prerequisites
- Install Rust: `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`
- For Android: `rustup target add aarch64-linux-android armv7-linux-androideabi`
- For Linux: `rustup target add x86_64-unknown-linux-gnu`

### Build for Linux
```bash
cd rust_lib
cargo build --release
```
Output: `target/release/libcalculator.so`

### Build for Android

use `cargo-ndk`

This avoids most linker headaches.

### 1\. Install Android NDK

Install via **Android Studio** or command line.

Typical NDK path:

- Linux/macOS:  
    `~/Android/Sdk/ndk/<version>`
    
- Windows:  
    `%LOCALAPPDATA%\Android\Sdk\ndk\<version>`
    

Make sure you know the path.

* * *
### 2\. Add the Rust target

```bash
rustup target add x86_64-linux-android
```

| Architecture | Rust target triple |
| --- | --- |
| ARM64 (armv8) | `aarch64-linux-android` |
| ARMv7-A | `armv7-linux-androideabi` |
| x86_64 | `x86_64-linux-android` |
| x86 | `i686-linux-android` |

* * *

### 3\. Install cargo-ndk

```bash
cargo install cargo-ndk
```

* * *

### 4\. Build

```bash
cargo ndk \
  --target x86_64-linux-android \
  --platform 21 \
  build --release
```

Output:

```
target/x86_64-linux-android/release/
```

✅ This is the **cleanest and safest** method.

* * *

## Step 2: Setup Flutter Project

### Create Flutter Project
```bash
flutter create fustcalculator -e --template=app
cd flutter_app
```

### Add path dependency to pubspec.yaml
```yaml
dependencies:
  flutter:
    sdk: flutter
  path: ^1.8.0
```

### Copy Rust libraries

#### For Android
Copy the compiled libraries to the Flutter Android project:

```bash
# Create directories
mkdir -p android/app/src/main/jniLibs/arm64-v8a
mkdir -p android/app/src/main/jniLibs/armeabi-v7a
mkdir -p android/app/src/main/jniLibs/x86_64

# Copy libraries
cp ../rust_lib/target/aarch64-linux-android/release/libcalculator.so \
   android/app/src/main/jniLibs/arm64-v8a/

cp ../rust_lib/target/armv7-linux-androideabi/release/libcalculator.so \
   android/app/src/main/jniLibs/armeabi-v7a/

cp ../rust_lib/target/x86_64-linux-android/release/libcalculator.so \
   android/app/src/main/jniLibs/x86_64/
```

#### For Linux
The library will be loaded from the system or you can bundle it:

```bash
# Option 1: Install system-wide
sudo cp ../rust_lib/target/release/libcalculator.so /usr/local/lib/
sudo ldconfig

# Option 2: Bundle with app (create linux directory structure) <-- Use this
mkdir -p linux/lib
cp ../rust_lib/target/release/libcalculator.so linux/lib/
```

If bundling, update `linux/CMakeLists.txt` to include the library:
```cmake
# Add this near the end of the file
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/lib/libcalculator.so" 
        DESTINATION "${INSTALL_BUNDLE_LIB_DIR}")
```

## Step 3: Run the App

### For Linux
```bash
flutter run -d linux
```

### For Android
```bash
flutter run -d android
```

## How It Works

### Rust Side
- `#[no_mangle]`: Prevents Rust from changing function names during compilation
- `pub extern "C"`: Makes functions callable from C (and other languages)
- `cdylib`: Creates a C-compatible dynamic library

### Flutter Side
- `dart:ffi`: Dart's Foreign Function Interface library
- `DynamicLibrary`: Loads the compiled Rust library
- `lookupFunction`: Finds and binds Rust functions to Dart functions
- Type definitions map Rust types (`f64`) to Dart types (`double`)

## Troubleshooting

**Library not found error:**
- Linux: Make sure library is in `/usr/local/lib/` or update `LD_LIBRARY_PATH`
- Android: Verify `.so` files are in correct `jniLibs` directories

**Build errors:**
- Ensure Rust targets are installed: `rustup target list --installed`
- Check Android NDK paths are correct
- For Android, verify API level compatibility (21+)

**Function not found:**
- Check function names match exactly (case-sensitive)
- Verify `#[no_mangle]` is present in Rust code
- Use `nm -D libcalculator.so` to list exported symbols

## Next Steps
- Add more complex calculations
- Handle errors properly (return Result types)
- Pass strings between Rust and Dart
- Create structs and pass complex data