function claude2 --wraps='env CLAUDE_CONFIG_DIR=$HOME/.claude-acc2 claude' --description 'alias claude2=env CLAUDE_CONFIG_DIR=$HOME/.claude-acc2 claude'
    env CLAUDE_CONFIG_DIR=$HOME/.claude-acc2 claude $argv
end
