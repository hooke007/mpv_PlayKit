--[[

文档_ save_global_props.conf

记录全局的属性变化，支持在下次程序启动时恢复，其对应数据保存在对应文件 saved-props.json
（选项 --save-position-on-quit 保存的是基于具体文件的属性，不要与 --watch-later-options 保存的属性相冲突）

可用的快捷键示例（在 input.conf 中写入）：
 <KEY>   script-message-to save_global_props clean_data     # 清除已记录的数据
 <KEY>   script-message-to save_global_props restore_data   # 手动恢复已保存的属性
 <KEY>   script-message-to save_global_props save_data      # 手动保存当前属性

]]

local mp = require "mp"
local options = require "mp.options"
local utils = require "mp.utils"

local opt = {
	load = true,

	mode      = 1,                     -- <1|2|3>
	props     = "volume,mute",
	dup_block = false,
	cache_dir = "~~/"
}
options.read_options(opt)

if opt.load == false then
	mp.msg.info("脚本已被初始化禁用")
	return
end

local function parse_version(version)
	if type(version) ~= "string" then
		return nil
	end

	local major, minor, patch = version:match("(%d+)%.(%d+)%.(%d+)")
	major = tonumber(major)
	minor = tonumber(minor)
	patch = tonumber(patch)
	if major == nil or minor == nil or patch == nil then
		return nil
	end
	return major, minor, patch
end

local function version_is_older(current, required)
	for index = 1, 3 do
		if current[index] < required[index] then
			return true
		end
		if current[index] > required[index] then
			return false
		end
	end
	return false
end

-- 原因：首个添加 --watch-later-options 选项的版本
local required_version = {0, 34, 0}
local mpv_version = mp.get_property_native("mpv-version", "unknown")
local major, minor, patch = parse_version(mpv_version)
if major == nil then
	mp.msg.warn("无法识别当前 mpv 版本 (" .. tostring(mpv_version) .. ")，已终止脚本。")
	return
end
if version_is_older({major, minor, patch}, required_version) then
	mp.msg.warn("当前 mpv 版本 (" .. tostring(mpv_version) .. ") 低于 " .. table.concat(required_version, ".") .. "，已终止脚本。")
	return
end

if opt.mode < 1 or opt.mode > 3 or opt.mode % 1 ~= 0 then
	mp.msg.error("mode 必须是 1、2 或 3，当前值为："
		.. tostring(opt.mode))
	return
end

local function split_list(input, option_name)
	local result = {}
	local seen = {}
	if type(input) ~= "string" then
		return result
	end

	for value in (input .. ","):gmatch("(.-),") do
		value = value:match("^%s*(.-)%s*$")
		if value ~= "" then
			if seen[value] then
				mp.msg.warn(option_name .. " 存在重复项目：" .. value)
			else
				seen[value] = true
				table.insert(result, value)
			end
		end
	end
	return result
end

local prop_names = split_list(opt.props, "props")
if #prop_names == 0 then
	mp.msg.error("props 未指定有效属性，已终止脚本。")
	return
end

local prop_set = {}
for _, prop_name in ipairs(prop_names) do
	prop_set[prop_name] = true
end

local watch_later_options = split_list(
	mp.get_property("watch-later-options", ""),
	"watch-later-options"
)
local has_duplicate = false
for _, prop_name in ipairs(prop_names) do
	for _, watch_later_option in ipairs(watch_later_options) do
		if prop_name == watch_later_option then
			has_duplicate = true
			mp.msg.warn("存在与 --watch-later-options 重合的项目： " .. prop_name)
		end
	end
end

if has_duplicate and opt.dup_block then
	mp.msg.warn("已自动禁用 全局属性保存恢复")
	return
end

local cache_dir, path_error = mp.command_native({"expand-path", opt.cache_dir})
if type(cache_dir) ~= "string" or cache_dir == "" then
	mp.msg.error("无法展开 cache_dir：" .. tostring(path_error or "路径为空"))
	return
end

local working_directory = mp.get_property("working-directory")
if type(working_directory) == "string" and working_directory ~= "" then
	cache_dir = utils.join_path(working_directory, cache_dir)
end

local data_file_path = utils.join_path(cache_dir, "saved-props.json")
local backup_file_path = data_file_path .. ".bak"
local temp_file_path = data_file_path .. ".tmp." .. tostring(math.floor(mp.get_property_number("pid") or 0))

local cleaned = false
local persistence_blocked = false
local dirty = false
local last_save_error = nil

local function report_save_error(message)
	if message ~= last_save_error then
		mp.msg.error(message)
		last_save_error = message
	end
end

local function block_persistence(message)
	persistence_blocked = true
	mp.msg.error(message)
end

local function ensure_cache_dir()
	local info = utils.file_info(cache_dir)
	if info ~= nil then
		if info.is_dir == true then
			return true
		end
		return nil, "路径已存在但不是目录"
	end

	local result
	if mp.get_property_native("platform") == "windows" then
		local env = utils.get_env_list()
		local filtered_env = {}
		local env_prefix = "MPV_SAVE_GLOBAL_PROPS_DIR="
		for _, entry in ipairs(env) do
			if entry:sub(1, #env_prefix):upper() ~= env_prefix then
				table.insert(filtered_env, entry)
			end
		end
		table.insert(filtered_env, env_prefix .. '"' .. cache_dir .. '"')
		result = utils.subprocess({
			args = {
				"cmd.exe",
				"/d",
				"/c",
				"mkdir %MPV_SAVE_GLOBAL_PROPS_DIR%",
			},
			env = filtered_env,
			playback_only = false,
			capture_stdout = false,
			capture_stderr = true,
		})
	else
		result = utils.subprocess({
			args = {"mkdir", "-p", cache_dir},
			playback_only = false,
			capture_stdout = false,
			capture_stderr = true,
		})
	end

	local new_info = utils.file_info(cache_dir)
	if new_info ~= nil and new_info.is_dir == true then
		return true
	end

	local detail
	if type(result) == "table" then
		detail = result.stderr
		if detail == nil or detail == "" then
			detail = result.error_string
		end
		if detail == nil or detail == "" then
			detail = "退出状态 " .. tostring(result.status)
		end
	end
	return nil, detail or "无法执行目录创建命令"
end

local function read_file(path)
	local file, open_error = io.open(path, "rb")
	if file == nil then
		return nil, open_error
	end

	local content, read_error = file:read("*a")
	local close_ok, close_error = file:close()
	if content == nil then
		return nil, read_error or "读取失败"
	end
	if close_ok == nil then
		return nil, close_error or "关闭文件失败"
	end
	return content
end

local function remove_file(path)
	local info = utils.file_info(path)
	if info == nil then
		return true
	end
	if info.is_file ~= true then
		return nil, "不是普通文件"
	end
	return os.remove(path)
end

local function quarantine_invalid_file(path, reason)
	local suffix = ".invalid."
		.. tostring(os.time()) .. "."
		.. tostring(math.floor(mp.get_property_number("pid") or 0))
	local quarantine_path = path .. suffix
	local counter = 1
	while utils.file_info(quarantine_path) ~= nil do
		quarantine_path = path .. suffix .. "." .. tostring(counter)
		counter = counter + 1
	end

	local renamed, rename_error = os.rename(path, quarantine_path)
	if renamed == nil then
		block_persistence("保存的属性文件无效，但无法隔离原文件：" .. tostring(rename_error) .. "；本次运行不会覆盖它。")
		return false
	end

	mp.msg.warn(reason .. " 已将原文件移至：" .. quarantine_path)
	return true
end

local function state_root_is_map(value)
	if type(value) ~= "table" then
		return false
	end

	local metatable = getmetatable(value)
	if metatable ~= nil and metatable.type == "ARRAY" then
		return false
	end

	for key in pairs(value) do
		if type(key) ~= "string" then
			return false
		end
	end
	return true
end

local function select_configured_state(value)
	local result = {}
	local ignored = false
	for key, item in pairs(value) do
		if prop_set[key] then
			result[key] = item
		else
			ignored = true
		end
	end
	if ignored then
		mp.msg.verbose("已忽略 saved-props.json 中不在 props 内的旧项目")
	end
	return result
end

local function read_data_file()
	local source_path = data_file_path
	local source_info = utils.file_info(source_path)

	if source_info == nil then
		local backup_info = utils.file_info(backup_file_path)
		if backup_info == nil then
			return {}
		end
		if backup_info.is_file ~= true then
			block_persistence("saved-props.json.bak 不是普通文件；本次运行不会写入状态。")
			return {}
		end

		local restored, restore_error = os.rename(backup_file_path, data_file_path)
		if restored ~= nil then
			mp.msg.warn("已从上次未完成写入的备份恢复 saved-props.json")
			source_path = data_file_path
		else
			mp.msg.warn("无法原地恢复 saved-props.json.bak：" .. tostring(restore_error) .. "；将直接读取备份")
			source_path = backup_file_path
		end
	elseif source_info.is_file ~= true then
		block_persistence("saved-props.json 不是普通文件；本次运行不会写入状态。")
		return {}
	end

	local content, read_error = read_file(source_path)
	if content == nil then
		block_persistence("无法读取 " .. source_path .. "：" .. tostring(read_error) .. "；本次运行不会覆盖它。")
		return {}
	end

	local value, parse_error = utils.parse_json(content)
	if parse_error ~= nil or not state_root_is_map(value) then
		local reason = "saved-props.json 不是有效的属性对象"
		if parse_error ~= nil then
			reason = reason .. "（" .. tostring(parse_error) .. "）"
		end
		quarantine_invalid_file(source_path, reason .. "。")
		return {}
	end

	persistence_blocked = false
	return select_configured_state(value)
end

local saved_data = {}
if opt.mode ~= 3 then
	saved_data = read_data_file()
end

local function encode_state()
	-- 顶层属性分别编码，确保数组或对象值也只占文件中的一行。
	local lines = {}
	for _, prop_name in ipairs(prop_names) do
		local value = saved_data[prop_name]
		if value ~= nil then
			local encoded_name, name_error = utils.format_json(prop_name)
			if encoded_name == nil then
				return nil, "无法编码属性名 " .. prop_name .. "：" .. tostring(name_error)
			end

			local encoded_value, value_error = utils.format_json(value)
			if encoded_value == nil then
				return nil, "无法编码属性 " .. prop_name .. "：" .. tostring(value_error)
			end
			table.insert(lines, {prop_name, encoded_name, encoded_value})
		end
	end

	table.sort(lines, function(left, right)
		return left[1] < right[1]
	end)

	if #lines == 0 then
		return "{}\n"
	end

	local content_lines = {}
	for index, line in ipairs(lines) do
		local suffix = index == #lines and "" or ","
		table.insert(content_lines, "  " .. line[2] .. ": " .. line[3] .. suffix)
	end
	return "{\n" .. table.concat(content_lines, "\n") .. "\n}\n"
end

local function write_file(path, content)
	local file, open_error = io.open(path, "wb")
	if file == nil then
		return nil, open_error
	end

	local write_ok, write_error = file:write(content)
	if write_ok ~= nil then
		local flush_ok, flush_error = file:flush()
		write_ok = flush_ok
		write_error = flush_error
	end
	local close_ok, close_error = file:close()

	if write_ok == nil then
		return nil, write_error or "写入失败"
	end
	if close_ok == nil then
		return nil, close_error or "关闭文件失败"
	end
	return true
end

local function replace_file(temp_path)
	local replaced, replace_error = os.rename(temp_path, data_file_path)
	if replaced ~= nil then
		local removed, remove_error = remove_file(backup_file_path)
		if removed == nil then
			mp.msg.warn("状态文件已更新，但无法删除旧备份：" .. tostring(remove_error))
		end
		return true
	end

	-- POSIX 可以直接覆盖目标；Windows 的 os.rename 通常不行，改走备份回退。
	local target_info = utils.file_info(data_file_path)
	if target_info == nil then
		return nil, replace_error
	end
	if target_info.is_file ~= true then
		return nil, "saved-props.json 不是普通文件"
	end

	local backup_removed, backup_remove_error = remove_file(backup_file_path)
	if backup_removed == nil then
		return nil, "无法删除旧备份：" .. tostring(backup_remove_error)
	end

	local backed_up, backup_error = os.rename(data_file_path, backup_file_path)
	if backed_up == nil then
		return nil, "无法准备替换状态文件：" .. tostring(backup_error)
	end

	replaced, replace_error = os.rename(temp_path, data_file_path)
	if replaced == nil then
		local restored, restore_error = os.rename(backup_file_path, data_file_path)
		if restored == nil then
			block_persistence("无法完成状态替换，且无法恢复备份："
				.. tostring(restore_error)
				.. "；备份保留在 " .. backup_file_path)
		end
		return nil, "无法替换状态文件：" .. tostring(replace_error)
	end

	local backup_removed_after, backup_remove_error_after =
		remove_file(backup_file_path)
	if backup_removed_after == nil then
		mp.msg.warn("状态文件已更新，但无法删除旧备份：" .. tostring(backup_remove_error_after))
	end
	return true
end

local function save_data_file()
	if cleaned or persistence_blocked then
		return false
	end

	local directory_ready, directory_error = ensure_cache_dir()
	if directory_ready == nil then
		report_save_error("无法创建 cache_dir " .. cache_dir .. "：" .. tostring(directory_error))
		return false
	end

	local content, encode_error = encode_state()
	if content == nil then
		report_save_error("无法生成属性状态：" .. tostring(encode_error))
		return false
	end

	local written, write_error = write_file(temp_file_path, content)
	if written == nil then
		remove_file(temp_file_path)
		report_save_error("无法写入临时状态文件：" .. tostring(write_error))
		return false
	end

	local replaced, replace_error = replace_file(temp_file_path)
	if replaced == nil then
		remove_file(temp_file_path)
		report_save_error("无法保存属性状态：" .. tostring(replace_error))
		return false
	end

	dirty = false
	last_save_error = nil
	return true
end

local function values_equal(left, right, visited)
	if left == right then
		return true
	end
	if type(left) ~= type(right) or type(left) ~= "table" then
		return false
	end
	local left_metatable = getmetatable(left)
	local right_metatable = getmetatable(right)
	local left_type = type(left_metatable) == "table" and left_metatable.type or nil
	local right_type = type(right_metatable) == "table" and right_metatable.type or nil
	if left_type ~= right_type then
		return false
	end

	visited = visited or {}
	visited[left] = visited[left] or {}
	if visited[left][right] then
		return true
	end
	visited[left][right] = true

	for key, value in pairs(left) do
		if not values_equal(value, right[key], visited) then
			return false
		end
	end
	for key in pairs(right) do
		if left[key] == nil then
			return false
		end
	end
	return true
end

local function set_saved_value(prop_name, value)
	if value == nil or values_equal(saved_data[prop_name], value) then
		return false
	end
	saved_data[prop_name] = value
	dirty = true
	return true
end

local function collect_current_properties()
	for _, prop_name in ipairs(prop_names) do
		local value, property_error = mp.get_property_native(prop_name)
		if value ~= nil then
			set_saved_value(prop_name, value)
		elseif property_error ~= nil then
			mp.msg.warn("无法读取属性 " .. prop_name .. "：" .. tostring(property_error))
		end
	end
end

local save_timer = nil

local function flush_dirty_state(force)
	if save_timer ~= nil then
		save_timer:kill()
	end
	if (force or dirty) and not cleaned then
		save_data_file()
	end
end

local function schedule_save()
	dirty = true
	if save_timer ~= nil then
		save_timer:kill()
		save_timer:resume()
	end
end

local function save_data()
	if save_timer ~= nil then
		save_timer:kill()
	end
	if cleaned then
		cleaned = false
	end

	collect_current_properties()
	if save_data_file() then
		mp.msg.info("已手动保存全局属性记录")
		mp.osd_message("已保存属性记录", 2)
	else
		mp.osd_message("保存属性记录失败", 2)
	end
end

local function restore_properties()
	local restored_count = 0
	local failed_count = 0
	for _, prop_name in ipairs(prop_names) do
		local value = saved_data[prop_name]
		if value ~= nil then
			local set_ok, set_error = mp.set_property_native(prop_name, value)
			if set_ok == nil then
				failed_count = failed_count + 1
				mp.msg.warn("无法恢复属性 " .. prop_name .. "：" .. tostring(set_error))
			else
				restored_count = restored_count + 1
			end
		end
	end
	return restored_count, failed_count
end

local function restore_data()
	if save_timer ~= nil then
		save_timer:kill()
	end

	saved_data = read_data_file()
	local restored_count, failed_count = restore_properties()
	if failed_count > 0 then
		mp.msg.warn("手动恢复完成 " .. tostring(restored_count) .. " 项，失败 " .. tostring(failed_count) .. " 项")
		mp.osd_message("部分属性恢复失败", 2)
	elseif restored_count > 0 then
		mp.msg.info("已手动恢复全局属性记录，共 " .. tostring(restored_count) .. " 项")
		mp.osd_message("已恢复属性记录", 2)
	else
		mp.msg.info("没有可恢复的全局属性记录")
		mp.osd_message("没有可恢复的属性记录", 2)
	end
end

local function observe_properties()
	local unavailable_properties = {}
	for _, prop_name in ipairs(prop_names) do
		mp.observe_property(prop_name, "native", function(_, value)
			if cleaned then
				return
			end
			if value == nil then
				if not unavailable_properties[prop_name] then
					mp.msg.warn("属性 " .. prop_name .. " 当前不可用，暂不更新保存值")
					unavailable_properties[prop_name] = true
				end
				return
			end
			unavailable_properties[prop_name] = false
			if set_saved_value(prop_name, value) then
				schedule_save()
			end
		end)
	end
end

local function clean_data_file()
	local clean_ok = true
	local clean_error = nil
	local paths = {data_file_path, backup_file_path, temp_file_path}

	for _, path in ipairs(paths) do
		local removed, remove_error = remove_file(path)
		if removed == nil then
			clean_ok = false
			clean_error = tostring(remove_error) .. "：" .. path
		end
	end

	if not clean_ok then
		mp.msg.error("清理属性记录失败：" .. tostring(clean_error))
		mp.osd_message("清理属性记录失败", 2)
		return
	end

	if save_timer ~= nil then
		save_timer:kill()
	end
	saved_data = {}
	dirty = false
	cleaned = true
	persistence_blocked = false
	mp.msg.info("全局属性保存恢复 已清理缓存")
	mp.osd_message("已清理记录的属性\n建议重启mpv", 2)
end

if opt.mode ~= 3 then
	restore_properties()
end
if opt.mode == 2 then
	save_timer = mp.add_timeout(0.5, flush_dirty_state, true)
	observe_properties()
end

mp.msg.info("正在运行 全局属性保存恢复 模式" .. opt.mode)

mp.register_event("shutdown", function()
	if cleaned or opt.mode == 3 then
		return
	end
	collect_current_properties()
	flush_dirty_state(true)
end)

mp.register_script_message("save_data", save_data)
mp.register_script_message("restore_data", restore_data)
mp.register_script_message("clean_data", clean_data_file)
