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

        set -l current_branch (command git branch --show-current)
        if test "$current_branch" != main; and test "$current_branch" != development
            echo "git sync: current branch must be main or development" >&2
            return 1
        end

        if test -n "$(command git status --porcelain)"
            echo "git sync: working tree must be clean before syncing" >&2
            return 1
        end

        command git fetch origin main development
        or return $status

        for branch in main development
            if not command git rev-parse --verify "$branch" >/dev/null 2>&1
                echo "git sync: local branch '$branch' does not exist" >&2
                return 1
            end

            if not command git rev-parse --verify "origin/$branch" >/dev/null 2>&1
                echo "git sync: remote branch 'origin/$branch' does not exist" >&2
                return 1
            end

            if not command git merge-base --is-ancestor "$branch" "origin/$branch"
                if not command git merge-base --is-ancestor "origin/$branch" "$branch"
                    echo "git sync: '$branch' has diverged from 'origin/$branch'; refusing to push" >&2
                    return 1
                end
            end
        end

        for branch in main development
            if command git merge-base --is-ancestor "$branch" "origin/$branch"
                if test "$current_branch" = "$branch"
                    command git merge --ff-only "origin/$branch"
                else
                    command git branch -f "$branch" "origin/$branch"
                end
                or return $status
            end
        end

        if command git merge-base --is-ancestor main development
            if test (command git rev-parse main) != (command git rev-parse development)
                if test "$current_branch" = main
                    command git merge --ff-only development
                else
                    command git branch -f main development
                end
                or return $status
            end
        else if command git merge-base --is-ancestor development main
            if test (command git rev-parse main) != (command git rev-parse development)
                if test "$current_branch" = development
                    command git merge --ff-only main
                else
                    command git branch -f development main
                end
                or return $status
            end
        else
            echo "git sync: main and development have diverged; refusing to push" >&2
            return 1
        end

        command git push origin main development
    else if test "$argv[1]" = tag
        $__fish_config_dir/scripts/git-tag-sync $argv[2..-1]
    else
        command git $argv
    end
end
