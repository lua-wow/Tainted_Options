# Tainted Options

In-game configuration panel for the [Tainted](https://github.com/lua-wow/Tainted) UI. Requires Tainted.

## Usage

1. Install both `Tainted` and `Tainted_Options`.
2. Type `/tainted config` (not available in combat).
3. Change settings and click **Apply**. The UI reloads with the new values.

Settings are saved per character. Only values that differ from Tainted's defaults are stored.

## Development

```bash
make help       # list commands
make luacheck   # run static analysis
```

Pushing a `v*` tag publishes a GitHub release with the zipped addon, built by [lua-wow/packager](https://github.com/lua-wow/packager) (`exclude.lst` lists what stays out).

## License

Please, read file [LICENSE](LICENSE)
