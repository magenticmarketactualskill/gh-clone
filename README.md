# gh-clone

A Ruby gem that provides a CLI tool for cloning repositories using GitHub's archive feature (via `gh` CLI) and emulating the same functionality for non-GitHub repositories.

## Features

- **GitHub Support**: Uses `gh` CLI to download repository archives from GitHub
- **Multi-Provider Support**: Emulates archive functionality for GitLab, Bitbucket, and custom git hosting
- **Configuration**: Flexible configuration via `.gh-clone/config.yml` files
- **Fast Cloning**: Downloads archives instead of full git history
- **Lightweight**: No full git clone overhead

## Installation

Install the gem:

```bash
gem install gh-clone
```

For GitHub support, ensure you have the `gh` CLI installed:

```bash
# macOS
brew install gh

# Linux
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh
```

## Usage

### Basic Usage

Clone from GitHub:

```bash
# Using full URL
gh-clone https://github.com/owner/repo

# Using shorthand
gh-clone owner/repo

# Specify a branch or tag
gh-clone owner/repo --ref v1.0.0
gh-clone owner/repo --ref develop
```

Clone from GitLab:

```bash
gh-clone https://gitlab.com/owner/repo
```

Clone from Bitbucket:

```bash
gh-clone https://bitbucket.org/owner/repo
```

Clone from custom git hosting:

```bash
gh-clone https://git.example.com/owner/repo --provider my-gitea
```

### Configuration

Initialize a configuration file:

```bash
gh-clone --init
```

This creates `.gh-clone/config.yml` in the current directory. You can also create a global configuration at `~/.gh-clone/config.yml`.

Example configuration:

```yaml
# Default branch/ref to use
default_ref: main

# Target directory for clones
target_dir: ~/projects

# Archive format preference
format: tar.gz

# Non-GitHub repository providers
providers:
  gitlab:
    base_url: https://gitlab.com
    archive_template: "{base_url}/{owner}/{repo}/-/archive/{ref}/{repo}-{ref}.tar.gz"
  
  bitbucket:
    base_url: https://bitbucket.org
    archive_template: "{base_url}/{owner}/{repo}/get/{ref}.tar.gz"
  
  my-gitea:
    base_url: https://git.example.com
    archive_template: "{base_url}/{owner}/{repo}/archive/{ref}.tar.gz"
```

View current configuration:

```bash
gh-clone --config
```

### CLI Options

```
gh-clone [REPOSITORY] [OPTIONS]

Options:
  --ref REF              Branch, tag, or commit to clone (default: main)
  --target-dir DIR       Directory to clone into (default: current directory)
  --provider PROVIDER    Provider name for custom git hosting
  --init                 Initialize configuration file
  --config               Show current configuration
  --version              Show version
  --help                 Show help message
```

## Configuration Precedence

Configuration is loaded in the following order (later sources override earlier ones):

1. Built-in defaults
2. Global configuration: `~/.gh-clone/config.yml`
3. Local configuration: `./.gh-clone/config.yml`
4. Command-line options

## How It Works

### GitHub Repositories

For GitHub repositories, `gh-clone` uses the `gh` CLI to download repository archives:

1. Detects GitHub URLs or `owner/repo` patterns
2. Uses `gh api` to download the repository archive
3. Extracts the archive to the target directory
4. Renames the extracted folder to match the repository name

### Non-GitHub Repositories

For non-GitHub repositories, `gh-clone` emulates the archive functionality:

1. Detects the repository provider (GitLab, Bitbucket, or custom)
2. Constructs the archive download URL using the provider's template
3. Downloads the archive via HTTP/HTTPS
4. Extracts and processes the archive similarly to GitHub

## Development

After checking out the repo, run `bundle install` to install dependencies.

Run tests:

```bash
bundle exec rake spec      # Run RSpec tests
bundle exec rake cucumber  # Run Cucumber tests
bundle exec rake           # Run all tests
```

Build and install locally:

```bash
gem build gh-clone.gemspec
gem install ./gh-clone-0.1.0.gem
```

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/manus/gh-clone.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
