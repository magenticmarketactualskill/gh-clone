# gh-clone Ruby Gem - Project Summary

## Executive Summary

**gh-clone** is a Ruby gem that provides a command-line interface for cloning repositories using archive downloads instead of full git clones. The gem supports GitHub repositories through the `gh` CLI and emulates the same functionality for non-GitHub platforms including GitLab, Bitbucket, and custom git hosting solutions.

## Key Features

### Core Capabilities

1. **GitHub Integration**
   - Native support for GitHub repositories via `gh` CLI
   - Handles HTTPS URLs, SSH URLs, and shorthand notation (`owner/repo`)
   - Downloads repository archives efficiently

2. **Multi-Provider Support**
   - Built-in support for GitLab and Bitbucket
   - Extensible configuration for custom git hosting platforms
   - Template-based URL construction for archive downloads

3. **Flexible Configuration**
   - Hierarchical configuration system (defaults → global → local → CLI)
   - Configuration files stored in `.gh-clone/config.yml`
   - Support for custom provider definitions

4. **Robust CLI**
   - Intuitive command-line interface built with Thor
   - Commands: `clone`, `init`, `config`, `version`
   - Comprehensive help system and error handling

## Architecture

### Component Overview

The gem follows a modular architecture with clear separation of concerns:

```
┌─────────────────────────────────────────────────────────┐
│                      CLI Layer                          │
│                  (Thor-based CLI)                       │
└────────────┬────────────────────────────────────────────┘
             │
             ├──────────────┬──────────────┬──────────────┐
             │              │              │              │
        ┌────▼────┐   ┌────▼────┐   ┌────▼────┐   ┌────▼────┐
        │ Config  │   │Detector │   │ GitHub  │   │ Generic │
        │         │   │         │   │ Handler │   │ Handler │
        └─────────┘   └─────────┘   └────┬────┘   └────┬────┘
                                          │              │
                                          └──────┬───────┘
                                                 │
                                           ┌────▼────┐
                                           │Extractor│
                                           └─────────┘
```

### Key Classes

1. **CLI** - Command-line interface and user interaction
2. **Config** - Configuration management and merging
3. **Detector** - Repository type and URL parsing
4. **GitHubHandler** - GitHub-specific archive handling
5. **GenericHandler** - Non-GitHub archive handling
6. **Extractor** - Archive extraction and file management

## Technical Specifications

### Dependencies

**Runtime Dependencies:**
- `thor` (~> 1.3) - CLI framework
- `rubyzip` (~> 2.3) - ZIP archive handling

**Development Dependencies:**
- `rspec` (~> 3.13) - Unit testing
- `cucumber` (~> 9.2) - Behavior-driven testing
- `rake` (~> 13.2) - Build automation

### Requirements

- Ruby >= 3.3.0
- `gh` CLI (for GitHub support)
- Standard Unix tools: `tar`, `gzip`

## Configuration System

### Configuration Hierarchy

The gem uses a three-tier configuration system with the following precedence:

1. **Built-in defaults** - Hardcoded sensible defaults
2. **Global configuration** - `~/.gh-clone/config.yml`
3. **Local configuration** - `./.gh-clone/config.yml`
4. **Command-line options** - Runtime overrides

### Configuration Schema

```yaml
default_ref: main                    # Default branch/tag
target_dir: .                        # Clone destination
format: tar.gz                       # Archive format

providers:
  gitlab:
    base_url: https://gitlab.com
    archive_template: "{base_url}/{owner}/{repo}/-/archive/{ref}/{repo}-{ref}.tar.gz"
  
  bitbucket:
    base_url: https://bitbucket.org
    archive_template: "{base_url}/{owner}/{repo}/get/{ref}.tar.gz"
  
  custom:
    my-gitea:
      base_url: https://git.example.com
      archive_template: "{base_url}/{owner}/{repo}/archive/{ref}.tar.gz"
```

## Usage Examples

### Basic Usage

```bash
# Clone from GitHub
gh-clone https://github.com/owner/repo
gh-clone owner/repo
gh-clone owner/repo --ref v1.0.0

# Clone from GitLab
gh-clone https://gitlab.com/owner/repo

# Clone from Bitbucket
gh-clone https://bitbucket.org/owner/repo

# Clone from custom git hosting
gh-clone https://git.example.com/owner/repo --provider my-gitea
```

### Configuration Management

```bash
# Initialize configuration
gh-clone init

# View current configuration
gh-clone config

# Initialize global configuration
gh-clone init --global
```

## Testing Results

### Test Coverage

- **11 RSpec unit tests** - All passing
- **Configuration management** - Fully tested
- **Repository detection** - All formats covered
- **CLI commands** - Verified functional
- **Gem building** - Successful

### Test Summary

```
✓ Configuration loading and merging
✓ Provider configuration retrieval
✓ GitHub URL detection (HTTPS, SSH, shorthand)
✓ GitLab URL detection
✓ Bitbucket URL detection
✓ Custom repository detection
✓ Invalid URL error handling
✓ CLI version command
✓ CLI help command
✓ CLI init command
✓ CLI config command
```

## Installation

### From Gem File

```bash
gem install ./gh-clone-0.1.0.gem
```

### From Source

```bash
cd gh-clone
bundle install
gem build gh-clone.gemspec
gem install ./gh-clone-0.1.0.gem
```

### Prerequisites

For GitHub support, install the GitHub CLI:

```bash
# macOS
brew install gh

# Ubuntu/Debian
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh
```

## Project Structure

```
gh-clone/
├── bin/
│   └── gh-clone                    # Executable entry point
├── lib/
│   ├── gh_clone.rb                 # Main module
│   └── gh_clone/
│       ├── version.rb              # Version constant
│       ├── cli.rb                  # CLI implementation
│       ├── config.rb               # Configuration management
│       ├── detector.rb             # Repository detection
│       ├── github_handler.rb       # GitHub handler
│       ├── generic_handler.rb      # Generic handler
│       └── extractor.rb            # Archive extraction
├── spec/
│   ├── spec_helper.rb
│   └── gh_clone/
│       ├── config_spec.rb          # Config tests
│       └── detector_spec.rb        # Detector tests
├── features/
│   ├── support/
│   │   └── env.rb
│   └── clone_repository.feature    # Cucumber scenarios
├── .gh-clone/
│   └── config.yml.example          # Example configuration
├── gh-clone.gemspec                # Gem specification
├── Gemfile                         # Dependencies
├── Rakefile                        # Build tasks
├── README.md                       # Documentation
├── LICENSE                         # MIT License
├── architecture.puml               # UML diagram source
├── architecture.png                # Architecture diagram
└── TEST_RESULTS.md                 # Test results
```

## Development Workflow

### Running Tests

```bash
# Run RSpec tests
bundle exec rspec

# Run Cucumber tests
bundle exec cucumber

# Run all tests
bundle exec rake
```

### Building the Gem

```bash
gem build gh-clone.gemspec
```

### Installing Locally

```bash
gem install ./gh-clone-0.1.0.gem
```

## Future Enhancements

### Potential Features

1. **Progress Indicators** - Visual feedback for large downloads
2. **Parallel Downloads** - Support for downloading multiple repositories
3. **Cache Management** - Local caching of downloaded archives
4. **Authentication** - Support for private repositories
5. **Shallow Clones** - Option to exclude certain directories
6. **Verification** - Checksum verification for downloads
7. **Batch Operations** - Clone multiple repositories from a list

### Provider Extensions

- **Gitea** - Native support for Gitea instances
- **Gogs** - Support for Gogs hosting
- **Azure DevOps** - Azure Repos integration
- **SourceForge** - Legacy platform support

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Version

**Current Version:** 0.1.0

## Author

Manus (dev@manus.im)

## Repository

https://github.com/manus/gh-clone

---

*This gem was created to provide a fast, lightweight alternative to full git clones when you only need the current state of a repository without its history.*
