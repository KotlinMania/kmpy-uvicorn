# kmpy-uvicorn

Kotlin Multiplatform transliteration scaffold for [uvicorn `v0.55.0`][upstream].

- **Upstream archive**: `uvicorn-0.55.0.tar.gz`
- **SHA-256**: `b65ae5f0f30cdcbc26a104b93d7d19723aa5f46fec3915a6c247d5795449331c`
- **License**: `BSD-3-Clause`
- **Kotlin namespace**: `io.github.kotlinmania.uvicorn`
- **Package source root**: `tmp/uvicorn-0.55.0/uvicorn/` (46 package `.py` modules)
- **Upstream source inventory (excl. tests/docs)**: 46 `.py`
- **Sibling `kmpy-*` dependencies**: `kmpy-click`, `kmpy-h11`

## Transliteration & Verification

```sh
./scripts/regenerate-python.sh
./scripts/regenerate-python.sh --check
./gradlew test
./gradlew build
```

[upstream]: https://github.com/Kludex/uvicorn
