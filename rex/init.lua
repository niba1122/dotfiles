-- Rex の設定（~/.config/rex/init.lua からリンクされる）
-- 変更したら `rex config reload` で反映、`rex config check` で確認。
-- ドキュメント: https://www.superlogical.com/rex/docs
--
-- ここに書けるもの:
--   rex.bind / rex.unbind  … キーバインド
--   rex.action             … `rex do 名前` で呼べる独自アクション
-- レイアウトを組む Lua スクリプトは scripts/ に置き、`rex do ~/.config/rex/scripts/xxx.lua` で実行する。
--
-- マシン名・ユーザー名に依存させない:
--   パスは ~ か os.getenv("HOME") で書き、/Users/<名前> を直書きしない。
--   SSH 先は ~/.ssh/config のエイリアス名で書く。
--   マシン固有の設定は同じディレクトリの local.lua に書く（Git 管理外）。

local here = debug.getinfo(1, "S").source:match("^@(.*/)") or ""
local f = io.open(here .. "local.lua", "r")
if f then
  f:close()
  dofile(here .. "local.lua")
end
