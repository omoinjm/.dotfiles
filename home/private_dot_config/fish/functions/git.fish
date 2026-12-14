# `git tag <version>` keeps the project's version files in step with the tag (see scripts/git-tag-sync).
# Everything else goes straight to git. `command git tag ...` or `git tag ... --no-sync` skips it.
function git --description 'git, with version-file sync on git tag'
    if test "$argv[1]" = sync
        if test (count $argv) -ne 1
            echo "usage: git sync" >&2
            return 2
        end

        if not command git rev-parse --show-toplevel >/dev/null 2>&1
            echo "git sync: not inside a Git repository" >&2
            return 1
        end

        command git checkout main
        or return $status

        command git pull origin development
        or return $status

        set -l unmerged (command git ls-files --unmerged)
        if test (count $unmerged) -gt 0
            echo "git sync: unresolved merge conflicts; refusing to push" >&2
            return 1
        end

        command git push origin main
    else if test "$argv[1]" = tag
        $__fish_config_dir/scripts/git-tag-sync $argv[2..-1]
    else
        command git $argv
    end
end
