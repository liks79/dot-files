# Kubernetes helpers — loaded only when kubectl exists.
(( $+commands[kubectl] )) || return 0

source <(kubectl completion zsh)

if (( $+commands[kubecolor] )); then
  alias kubectl="kubecolor"
  alias k="kubecolor"
  compdef kubecolor=kubectl
  export KUBECOLOR_PAGING=auto
  export KUBECOLOR_PRESET=dark          # dark | light
  alias watch='KUBECOLOR_FORCE_COLORS=auto watch --color '
else
  alias k="kubectl"
fi
compdef __start_kubectl k
