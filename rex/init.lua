-- Rex の設定（~/.config/rex/init.lua からリンクされる）
-- 変更したら `rex config reload` で反映、`rex config check` で確認。
-- ドキュメント: https://www.superlogical.com/rex/docs
--
-- ここに書けるもの:
--   rex.bind / rex.unbind  … キーバインド
--   rex.action             … `rex do 名前` やコマンドパレットで呼べる独自アクション
-- レイアウトを組む Lua スクリプトは scripts/ に置き、`rex do ~/.config/rex/scripts/xxx.lua` で実行する。
--
-- マシン名・ユーザー名に依存させない:
--   パスは ~ か os.getenv("HOME") で書き、/Users/<名前> を直書きしない。
--   SSH 先は ~/.ssh/config のエイリアス名で書く。
--   マシン固有の設定は同じディレクトリの local.lua に書く（Git 管理外）。

local HOME = os.getenv("HOME")

local function expand(p)
  if p:sub(1, 1) == "~" then return HOME .. p:sub(2) end
  return p
end


-- 新しいタブ（New Claude Tab など）の設定。local.lua から書き換えてよい。
--   dir:   タブを開くディレクトリ
--   modes: コマンドパレットに出るアクション。input はシェル起動後に打ち込むコマンド
tab_config = {
  dir = "~/dev",
  modes = {
    { name = "new_claude_tab", title = "New Claude Tab", input = "claude" },
    { name = "new_claude_remote_control_tab", title = "New Claude Remote Control Tab", input = "claude remote-control" },
    { name = "new_codex_tab",  title = "New Codex Tab",  input = "codex" },
    { name = "new_shell_tab",  title = "New Shell Tab" },
  },
}

local function open_tab(ctx, mode, dir)
  local options = { cwd = expand(dir or tab_config.dir) }
  if mode.input then options.initial_input = mode.input .. "\r" end
  local w, err = rex.session.new_window{
    session_id = ctx.session_id,
    layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = options },
  }
  if not w then error(err, 0) end
  return { window_id = w.window_id }
end

-- マシン固有の設定（tab_config の書き換えなど）
local here = debug.getinfo(1, "S").source:match("^@(.*/)") or ""
local f = io.open(here .. "local.lua", "r")
if f then
  f:close()
  dofile(here .. "local.lua")
end

for _, mode in ipairs(tab_config.modes) do
  rex.action{
    name = mode.name, title = mode.title, category = "Tabs",
    keywords = "tab new " .. (mode.input or "shell"),
    args = { dir = "string?" },
    run = function(ctx, args) return open_tab(ctx, mode, args.dir) end,
  }
end
