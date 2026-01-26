# Node.js 18 for iOS

Run Node.js natively on your jailbroken iPhone.

## Requirements

- Jailbroken iOS 15+ device (Dopamine rootless)
- ~75MB free storage

## Installation

### Method 1: Install .deb Package (Recommended)

```bash
# On iPhone
dpkg -i nodejs_18.20.4-1_iphoneos-arm64.deb
```

### Method 2: Add Repo

Add our repo to your package manager:
```
https://imcynic.github.io/nodejs-ios/
```

## Usage

```bash
# Check version
node --version

# Run a script
node script.js

# Start REPL
node

# Run with npm (if installed separately)
npm install express
```

## Included Components

| Component | Version | Size |
|-----------|---------|------|
| Node.js | 18.20.4 | ~71MB |

## Technical Details

### V8 Flags Used

The wrapper script applies these V8 flags for iOS stability:

- `--no-wasm-code-gc` - Prevents WebAssembly GC crash
- `--no-opt` - Disables TurboFan JIT optimizer
- `--no-sparkplug` - Disables Sparkplug baseline compiler
- `--single-threaded` - Single-threaded V8 execution
- `--liftoff` - Uses Liftoff WASM baseline compiler
- `--no-wasm-tier-up` - Prevents WASM tier-up to TurboFan

### Why These Flags?

iOS has strict code signing requirements that prevent traditional JIT compilation. These flags configure V8 to use interpreter mode and the simpler Liftoff compiler, which work within iOS's security constraints on jailbroken devices.

### JIT Entitlements

The Node.js binary is signed with special entitlements that allow:
- Dynamic code generation (required for V8)
- JIT compilation (required for WebAssembly)
- Library validation bypass

## Files Installed

```
/var/jb/usr/local/
├── bin/
│   └── node              # Wrapper script with V8 flags
└── lib/nodejs/
    ├── node              # Node.js binary (71MB)
    └── entitlements.xml  # JIT entitlements
```

## Troubleshooting

### "Bus error" or "Segmentation fault"
Make sure Node.js is properly signed with JIT entitlements:
```bash
ldid -S/var/jb/usr/local/lib/nodejs/entitlements.xml /var/jb/usr/local/lib/nodejs/node
```

### "command not found: node"
Either run `source ~/.zshrc` or use the full path:
```bash
/var/jb/usr/local/bin/node
```

### Performance

Node.js runs slower on iOS than desktop due to JIT restrictions. For CPU-intensive tasks, expect 2-5x slower performance. I/O operations and network requests perform normally.

## Building the Package

On a Linux/macOS system with dpkg-deb:

```bash
# If you have the node binary
NODE_BINARY=/path/to/node ./build-deb.sh

# Or copy from ClaudeCode-iOS
cp ../ClaudeCode-iOS/node .
./build-deb.sh
```

Output: `dist/nodejs_18.20.4-1_iphoneos-arm64.deb`

## Related Projects

- [Claude Code for iOS](https://github.com/imcynic/claude-code-ios) - Claude Code CLI bundled with Node.js
- [nodejs-mobile](https://github.com/nickscha/nodejs-mobile) - iOS Node.js patches

## License

Node.js is licensed under the MIT License.
This package is for personal use on jailbroken devices.
