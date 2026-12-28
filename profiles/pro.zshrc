# Set up Homebrew before the shared shell initializes completions.
path+=(/opt/homebrew/bin /opt/homebrew/sbin)
fpath+=(/opt/homebrew/share/zsh/site-functions)
source "$HOME/dotfiles/.zshrc"

# Secrets
if command -v security > /dev/null 2>&1; then
    export ANTHROPIC_API_KEY=$(security find-generic-password -a "$USER" -s 'ANTHROPIC_API_KEY' -w)
    [[ -r ~/.openai_api_key ]] && export OPENAI_API_KEY="$(<~/.openai_api_key)"
fi

alias t3='open -a "T3 Code (Nightly)"'
alias c='cursor .'
alias ic='c' # i keep trying to enter insert mode
alias pdf='pnpm run dev:fresh'
# poetry
alias pm='poetry run python -m'
alias ptu='poetry run pytest -n auto tests/unit/'
alias pti='poetry run pytest tests/integration/'

# python
autoflake_staged() {
  local git_root files
  git_root=$(git rev-parse --show-toplevel)

  # Collect staged Python files (absolute paths, one per line)
  files=$(git diff --cached --name-only --diff-filter=ACM -- '*.py' | sed "s|^|$git_root/|")

  if [[ -z "$files" ]]; then
    echo "No staged Python files."
    return 0
  fi

  echo "Running autoflake on staged Python files..."
  # Use xargs -0 to handle spaces safely
  echo "$files" | tr '\n' '\0' | xargs -0 poetry run autoflake --remove-all-unused-imports --in-place

  echo "✅ Autoflake complete."
}
alias ui=autoflake_staged
alias pnv='$(poetry env activate)'
alias main='git checkout main; git pull; git fetch -p'
alias mvnpush='mvn clean install && git push'
alias ngpush='npm run lint && npm run test_ci && git push'

# colima
# export DOCKER_HOST="unix://$HOME/.colima/docker.sock"
unset DOCKET_HOST

# brew
export PATH="/home/linuxbrew/.linuxbrew/bin:/opt/homebrew/opt/unzip/bin:$PATH"

# bun
export PATH="$HOME/.bun/bin:$PATH"
# Pyenv (lazy loaded)
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
_pyenv_init() {
  unfunction pyenv 2>/dev/null
  eval "$(command pyenv init -)"
}
pyenv() { _pyenv_init; pyenv "$@" }
# Local dev
export LOCAL_DATABASE=true
alias b='cd backend'
alias f='cd frontend'
alias dcu='docker compose up -d'
alias dcd='docker compose down'

# AWS
export AWS_PROFILE='shared-services-dev'
alias asl='aws sso login --profile $AWS_PROFILE'
alias ae='unset AWS_ACCESS_KEY_ID AWS_CREDENTIAL_EXPIRATION AWS_SECRET_ACCESS_KEY && eval "$(aws configure export-credentials --format env)"'
alias ap='ae && pd'

# GCP
alias gl='gcloud auth application-default login'


alias ag='asl & gl & wait'

# claude
alias cc='claude --dangerously-skip-permissions'

# make
alias ma='VERBOSE=true make api'
alias mt='VERBOSE=true make task-server'

alias pp='pwd | pbcopy'

# Source custom functions
for function_file in ~/.zsh/functions/*.zsh(N); do
  source $function_file
done

change_environment() {
    if [ -z "$1" ]; then
        echo "Usage: cn <environment>"
        echo "       cn <environment> dangerous"
        echo "       cn <prefix> <environment>"
        echo "Example: cn dev                  → shared-services-dev"
        echo "Example: cn prod dangerous        → shared-services-prod-dangerous"
        echo "Example: cn mycompany prod        → mycompany-prod"
        return 1
    fi

    if [ -z "$2" ]; then
        export ENVIRONMENT=$1
        export AWS_PROFILE=shared-services-$1
    elif [[ "$2" == "dangerous" ]]; then
        export ENVIRONMENT=$1
        export AWS_PROFILE=shared-services-$1-$2
    else
        export ENVIRONMENT=$2
        export AWS_PROFILE=$1-$2
    fi
    aws_sso_login_if_needed
    echo "AWS_PROFILE=$AWS_PROFILE"
}
alias cn=change_environment

aws_sso_login_if_needed() {
    env -u AWS_ACCESS_KEY_ID \
        -u AWS_SECRET_ACCESS_KEY \
        -u AWS_SESSION_TOKEN \
        -u AWS_SECURITY_TOKEN \
        -u AWS_CREDENTIAL_EXPIRATION \
        aws sts get-caller-identity --profile "$AWS_PROFILE" >/dev/null 2>&1

    if [ $? -ne 0 ]; then
        aws sso login --profile "$AWS_PROFILE"
    fi
}

# SDKMAN (lazy loaded)
export SDKMAN_DIR="$HOME/.sdkman"
_sdkman_init() {
  [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"
  # Remove the aliases after first use
  for cmd in sdk java gradle maven kotlin scala sbt; do
    unalias $cmd 2>/dev/null
  done
}
# Create aliases for lazy loading
for cmd in sdk java gradle maven kotlin scala sbt; do
  alias $cmd="_sdkman_init; $cmd"
done

# The next line updates PATH for the Google Cloud SDK.
if [ -f '$HOME/google-cloud-sdk/path.zsh.inc' ]; then . '$HOME/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '$HOME/google-cloud-sdk/completion.zsh.inc' ]; then . '$HOME/google-cloud-sdk/completion.zsh.inc'; fi

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"


[[ -r ~/.daytona.completion_script.zsh ]] && source ~/.daytona.completion_script.zsh
[[ -r ~/.config/vite-plus/env ]] && source ~/.config/vite-plus/env
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi
