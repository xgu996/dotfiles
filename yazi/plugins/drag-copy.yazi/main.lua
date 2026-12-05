local get_cwd = ya.sync(function()
	return tostring(cx.active.current.cwd)
end)

local function run_import(value, cwd, mode)
	local script = [=[
emulate -L zsh
raw=$1
dest=$2
mode=$3
count=0

for src in ${(z)raw}; do
	src=${(Q)src}
	if [[ ! -e "$src" ]]; then
		print -ru2 -- "Not found: $src"
		exit 1
	fi

	if [[ "$mode" == "move" ]]; then
		mv -n -- "$src" "$dest"/ || exit 1
	else
		cp -R -n -- "$src" "$dest"/ || exit 1
	fi
	count=$((count + 1))
done

print -r -- "$count"
]=]

	local child, err = Command("zsh")
		:arg("-fc")
		:arg(script)
		:arg("drag-copy")
		:arg(value)
		:arg(cwd)
		:arg(mode)
		:spawn()

	if not child then
		return nil, "Spawn failed: " .. tostring(err)
	end

	local output, wait_err = child:wait()
	if not output or not output.success then
		local stderr = output and output.stderr or tostring(wait_err)
		return nil, stderr
	end

	return output.stdout:gsub("%s+$", ""), nil
end

local function entry(_, job)
	local mode = job.args[1] == "move" and "move" or "copy"
	local cwd = get_cwd()
	local title = mode == "move" and "Move dropped files here" or "Copy dropped files here"

	local value, event = ya.input({
		title = title .. " (drag files into this box)",
		pos = { "center", w = 60, h = 3 },
	})

	if event ~= 1 or not value or value == "" then
		return
	end

	local count, err = run_import(value, cwd, mode)
	if err then
		ya.notify({
			title = "Drag Copy",
			content = err,
			level = "error",
			timeout = 5,
		})
		return
	end

	ya.notify({
		title = "Drag Copy",
		content = string.format("%s %s item(s) into %s", mode == "move" and "Moved" or "Copied", count, cwd),
		level = "info",
		timeout = 2,
	})
end

return { entry = entry }
