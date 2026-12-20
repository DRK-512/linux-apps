# File Formattors

## C/C++
Uses clang-format with .clang-format<br>
To view diff between file and formatted version
```bash
clang-format --dry-run --Werror -style=file <FILE_NAME>
```
To apply file format
```bash
clang-format -i -style=file <FILE_NAME>
```
## Python
Uses flake8 to abide by PEP8 standard<br>
To view diff between file and formatted version<br>
```bash
pylint --rcfile='${cfg_dir}/.pylintrc' <FILE_NAME>
```
To apply file format<br>
```bash
autopep8 --in-place <FILE_NAME>
```

## Rust
Uses 'cargo fmt' with rustfmt.toml<br>
To view diff between file and formatted version
```bash
rustfmt --check --config-path '${cfg_dir}/rustfmt.toml' <FILE_NAME>
```
To apply file format
```bash
rustfmt --config-path '${cfg_dir}/rustfmt.toml' <FILE_NAME>
```

## Bash & Dockerfile
Uses 'shfmt' with .editorconfig
- NOTE: a .editorconfig file must exist in the directory you are running the shfmt command

To view diff between file and formatted version
```bash
shfmt -d <FILE_NAME>
```
To apply file format
```bash
shfmt -w <FILE_NAME>
```

## CMake
Uses 'cmake-format' with .cmake-format.yaml<br>
To view diff between file and formatted version
```bash
cmake-format -c '${cfg_dir}/cmake-format.yaml' --check <FILE_NAME>
```
To apply file format
```bash
cmake-format -c '${cfg_dir}/cmake-format.yaml' -i <FILE_NAME>
```
