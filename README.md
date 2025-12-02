# purl

A CLI application built with Cobra, Viper, and pterm

## Overview

purl is a multi-protocol ping utility tool that combines various ping mechanisms into a single command-line interface. Built with Go using the Cobra CLI framework, Viper configuration management, and pterm for beautiful terminal output.

## Features

- HTTP ping functionality for monitoring web endpoints
- Version command showing application information
- Configurable via environment variables and YAML files
- Structured logging with customizable log levels
- Signal handling for graceful termination
- ISO 8601 timestamp output
- Response time measurements in milliseconds

## Installation

### Homebrew

TBD

### Build from Source

```bash
# Clone the repository
git clone https://github.com/DimmKirr/purl
cd purl

# Build the binary
task build

# Install to system
task install
```

## Usage

### HTTP Ping

Ping a URL with HTTP GET requests:

```bash
purl https://example.com
```

Output:
```
2025-11-01T12:34:56Z 200 45ms
2025-11-01T12:34:57Z 200 42ms
2025-11-01T12:34:58Z 200 48ms
```

### Version

Display version information:

```bash
purl version
```

### Global Flags

- `--config <file>`: Path to configuration file
- `--log-level <level>`: Log level (debug, info, warn, error). Default: info
- `--quiet`: Enable quiet mode to suppress non-error output

Example:
```bash
purl --log-level debug https://example.com
purl --quiet https://example.com
```

## Configuration

Configuration can be provided via YAML files or environment variables.

### Config File

Place a `purl.yaml` file in the current directory or home directory:

```yaml
log_level: info
log_plain_text: false
```

### Environment Variables

Set environment variables with the `PURL_` prefix:

```bash
export PURL_LOG_LEVEL=debug
export PURL_LOG_PLAIN_TEXT=true
purl https://example.com
```
