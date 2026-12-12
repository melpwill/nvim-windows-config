-- Windows向けNeovim設定

-- 標準のnetrwを無効化し、ファイルツリーをnvim-treeに置き換える
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Leaderキーはプラグインやキーマッピングより先に設定する
vim.g.mapleader = ","
vim.g.maplocalleader = "\\"

-- Emmetの言語設定
vim.g.user_emmet_settings = { variables = { lang = "ja" } }

local opt = vim.opt

-- ファイルとバッファの設定
-- Neovim内部はUTF-8。既存ファイルはUTF-8を優先し、WindowsのCP932も読み込む
-- 文字コードの自動判定は完全ではないため、文字化け時は:EditCP932で明示的に再読込する
opt.fileformats = { "unix", "dos", "mac" }
opt.fileencodings = { "ucs-bom", "utf-8", "cp932", "latin1" }
opt.backup = false
opt.swapfile = false
opt.undofile = true
opt.autoread = true
opt.hidden = true
opt.history = 5000
opt.backspace = { "indent", "eol", "start" }

-- インデント設定
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = false
opt.autoindent = true
opt.smartindent = true

-- 空白文字の表示とスペルチェック
opt.list = true
opt.listchars = {
  tab = vim.fn.nr2char(0x00A6) .. "_",
  trail = "~",
  nbsp = "~",
}
-- 日本語の文章・コメントを英語のスペルチェックで誤検知しないよう初期状態はOFF
-- 英語の文書だけ確認したい場合は :setlocal spell を使用する
opt.spell = false

-- 検索設定
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.wrapscan = true
opt.hlsearch = true

-- 表示とカーソル移動
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.ruler = true
opt.showmatch = true
opt.showcmd = true
opt.showmode = false
opt.virtualedit = "onemore"
opt.laststatus = 2
opt.wildmenu = true
opt.wildmode = { "list:longest" }
opt.termguicolors = true
-- ObsidianのMarkdown表示機能（リンクや装飾のconceal）を有効化する
opt.conceallevel = 2
opt.signcolumn = "yes"
opt.splitright = true
opt.splitbelow = true

-- VSCodeに近い操作性を確保する（既存のVimキー操作は維持）
opt.mouse = "a"
opt.scrolloff = 5
opt.updatetime = 250
opt.timeoutlen = 700
opt.confirm = true -- 未保存の変更がある場合は終了前に確認する

-- 通常のヤンクと貼り付けでWindowsのクリップボードを使用する
opt.clipboard = "unnamedplus"

-- ステータスラインにGitブランチを表示する（既存のlightline + vim-fugitiveを使用）
vim.g.lightline = {
  active = {
    left = {
      { "mode", "paste" },
      { "gitbranch", "readonly", "filename", "modified" },
    },
  },
  component_function = {
    gitbranch = "FugitiveHead",
  },
}

-- キーマッピング
local map = vim.keymap.set
local silent = { silent = true }

-- jj はIMEが直接ASCII入力している場合のみ有効。日本語変換中はIMEにキーが渡る
-- Google日本語入力とCorvusSKKはOS側のIMEであり、ここでは強制的に切り替えない
map("i", "jj", "<Esc>", { desc = "挿入モードを終了（IME英数入力時）" })
map("i", "<C-t>", [[<Esc><Left>"zx"zpa]], { desc = "Move character to the right" })
map("n", "j", "gj", { desc = "Move one displayed line down" })
map("n", "k", "gk", { desc = "Move one displayed line up" })
map("n", "<C-o>", ":<C-u>call append(line('.'), '')<CR>j", silent)
map("n", "<Esc><Esc>", "<Cmd>nohlsearch<CR>", silent)

-- カーソル位置の単語を検索レジスタ（/）に登録して強調表示する
map("n", "<Space><Space>", function()
  local word = vim.fn.expand("<cword>")
  if word == "" then
    return
  end
  vim.fn.setreg("/", [[\<]] .. vim.fn.escape(word, [[\/]]) .. [[\>]])
  opt.hlsearch = true
end, { desc = "Highlight current word" })

-- 置換用ショートカット
map("n", "#", "<Space><Space>:%s/<C-r>///g<Left><Left>", { remap = true })

-- ヤンク・貼り付け後のカーソル位置を操作対象の末尾に合わせる
map("x", "y", "y`]", silent)
map("x", "p", "p`]", silent)
map("n", "p", "p`]", silent)
map("x", "v", "$h")

-- 分割ウィンドウ間の移動とサイズ変更
map("n", "<C-h>", "<C-w>h", silent)
map("n", "<C-j>", "<C-w>j", silent)
map("n", "<C-k>", "<C-w>k", silent)
map("n", "<C-l>", "<C-w>l", silent)
map("n", "<S-Left>", "<C-w><", silent)
map("n", "<S-Right>", "<C-w>>", silent)
map("n", "<S-Up>", "<C-w>-", silent)
map("n", "<S-Down>", "<C-w>+", silent)

-- NORMAL/Terminalモードでペイン操作をAlt系に統一する
-- Alt+H/J/K/L: 左/下/上/右のペインへ移動
-- Alt+Shift+H/J/K/L: 幅を縮小/高さを拡大/高さを縮小/幅を拡大
-- Windows TerminalからAlt+Shift+文字が渡る場合、Shift付きは大文字として届く
-- TerminalモードではNeovimのNORMALモードに戻してからウィンドウ操作する
local pane_directions = {
  { key = "h", direction = "h", label = "左" },
  { key = "j", direction = "j", label = "下" },
  { key = "k", direction = "k", label = "上" },
  { key = "l", direction = "l", label = "右" },
}

for _, item in ipairs(pane_directions) do
  local key = "<M-" .. item.key .. ">"
  local operation = "<C-w>" .. item.direction
  map("n", key, operation, { silent = true, desc = item.label .. "のペインへ移動" })
  map("t", key, "<C-\\><C-n>" .. operation, {
    silent = true,
    desc = "Terminal: " .. item.label .. "のペインへ移動",
  })
end

local pane_resizes = {
  { key = "H", command = "vertical resize -2", label = "ペインの横幅を狭める" },
  { key = "J", command = "resize +2", label = "ペインの高さを増やす" },
  { key = "K", command = "resize -2", label = "ペインの高さを減らす" },
  { key = "L", command = "vertical resize +2", label = "ペインの横幅を広げる" },
}

for _, item in ipairs(pane_resizes) do
  local key = "<M-" .. item.key .. ">"
  local operation = "<Cmd>" .. item.command .. "<CR>"
  map("n", key, operation, { silent = true, desc = item.label })
  map("t", key, "<C-\\><C-n>" .. operation, {
    silent = true,
    desc = "Terminal: " .. item.label,
  })
end

-- コマンドラインでEmacs風のキー操作を使用する
local command_line_maps = {
  ["<C-p>"] = "<Up>",
  ["<C-n>"] = "<Down>",
  ["<C-b>"] = "<Left>",
  ["<C-f>"] = "<Right>",
  ["<C-a>"] = "<Home>",
  ["<C-e>"] = "<End>",
  ["<C-d>"] = "<Del>",
}
for lhs, rhs in pairs(command_line_maps) do
  map("c", lhs, rhs)
end

-- Leaderキーマッピング
map("n", "<leader>w", "<Cmd>write<CR>", silent)
-- q/wqはエディター全体の終了に統一し、個別ペインは:closeで閉じる。
map("n", "<leader>q", "<Cmd>confirm qall<CR>", { desc = "Neovim全体を終了する" })
map("n", "<leader>wq", "<Cmd>SaveQuitAll<CR>", { desc = "全ファイルを保存して終了する" })
map("n", "<leader>vs", "<Cmd>vsplit<CR>", silent)
map("n", "<leader>ss", "<Cmd>split<CR>", silent)
map("n", "<leader>h", "^")
map("n", "<leader>l", "$")
map("x", "<leader>y", '"+y')
map("x", "<leader>d", '"+d')
map({ "n", "x" }, "<leader>p", '"+p')
map({ "n", "x" }, "<leader>P", '"+P')

-- 独自のExコマンド
vim.api.nvim_create_user_command("Ss", "split", {})
vim.api.nvim_create_user_command("P", function()
  opt.paste = true
end, {})
vim.api.nvim_create_user_command("Np", function()
  opt.paste = false
end, {})
vim.api.nvim_create_user_command("I", function()
  opt.list = not opt.list:get()
end, {})

-- Windowsの日本語ファイルを文字コードを指定して安全に開き直す
-- 未保存の変更があれば再読込せず、変更の消失を防止する
local function reopen_with_encoding(encoding)
  if vim.bo.modified then
    vim.notify("未保存の変更があります。保存するか破棄してから実行してください。", vim.log.levels.WARN)
    return
  end
  if vim.api.nvim_buf_get_name(0) == "" then
    vim.notify("ファイルを開いてから実行してください。", vim.log.levels.WARN)
    return
  end
  vim.cmd("edit ++enc=" .. encoding)
end
vim.api.nvim_create_user_command("EditCP932", function()
  reopen_with_encoding("cp932")
end, { desc = "現在のファイルをCP932として再読込する" })
vim.api.nvim_create_user_command("EditUTF8", function()
  reopen_with_encoding("utf-8")
end, { desc = "現在のファイルをUTF-8として再読込する" })

-- ファイルを開いた際に前回のカーソル位置へ復帰する
local group = vim.api.nvim_create_augroup("UserInit", { clear = true })
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function(event)
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local line = mark[1]
    if line > 0 and line <= vim.api.nvim_buf_line_count(event.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- 全角スペースを強調表示
local function set_custom_highlights()
  vim.api.nvim_set_hl(0, "FullWidthSpace", { bg = "#5f005f" })
end
vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = set_custom_highlights,
})
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
  group = group,
  callback = function()
    if not vim.w.fullwidth_space_match_id then
      vim.w.fullwidth_space_match_id = vim.fn.matchadd("FullWidthSpace", vim.fn.nr2char(0x3000))
    end
  end,
})

-- lazy.nvimの初期導入処理、PATHからGitを実行できる必要がある
local lazy_path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazy_path) then
  local repository = "https://github.com/folke/lazy.nvim.git"
  local output = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable", repository, lazy_path,
  })
  if vim.v.shell_error ~= 0 then
    error("Failed to install lazy.nvim:\n" .. output)
  end
end
opt.rtp:prepend(lazy_path)

-- Claude CodeはWindowsのWinGet版でclaude.exeとして提供される
-- NeovimのPATHが古い場合にも、WinGetのインストール先から実体を探す
-- ユーザー名やインストール先を固定せず、OSの環境変数から解決する
local function resolve_claude_executable()
  local is_windows = vim.fn.has("win32") == 1
  local command_names = is_windows and { "claude.exe", "claude" } or { "claude" }

  for _, command in ipairs(command_names) do
    local path = vim.fn.exepath(command)
    if path ~= "" and vim.fn.executable(path) == 1 then
      return path
    end
  end

  if is_windows and vim.env.LOCALAPPDATA and vim.env.LOCALAPPDATA ~= "" then
    local packages = vim.env.LOCALAPPDATA:gsub("\\", "/") .. "/Microsoft/WinGet/Packages"
    local pattern = packages .. "/Anthropic.ClaudeCode_*/claude.exe"
    for _, path in ipairs(vim.fn.glob(pattern, false, true)) do
      if vim.fn.executable(path) == 1 then
        return path
      end
    end
  end

  -- 未導入時には既存のチェック処理で警告を表示する
  return is_windows and "claude.exe" or "claude"
end

local claude_executable = resolve_claude_executable()

-- Windowsのnpm版Codexはcodex.cmd経由で起動できる
-- Neovimのexecutable()は.cmdを直接認識しない環境があるため、cmd.exe経由で実行する
-- npmの内部ディレクトリ構造には依存せず、実在するラッパーを探す
local function resolve_codex_command()
  if vim.fn.has("win32") ~= 1 then
    return { "codex" }
  end

  -- ネイティブのcodex.exeがある場合はそちらを優先する
  local native_executable = vim.fn.exepath("codex.exe")
  if native_executable ~= "" and vim.fn.executable(native_executable) == 1 then
    return { native_executable }
  end

  local command_shell = "cmd.exe"
  if vim.fn.executable(command_shell) ~= 1 then
    command_shell = vim.env.ComSpec or command_shell
  end
  if vim.fn.executable(command_shell) ~= 1 then
    return { "codex.cmd" }
  end

  local candidates = {}
  local seen = {}
  local function add_candidate(path)
    if type(path) ~= "string" or path == "" then
      return
    end
    local normalized = vim.fs.normalize(path)
    local key = normalized:lower()
    if not seen[key] then
      seen[key] = true
      candidates[#candidates + 1] = normalized
    end
  end

  -- PATH / nvm-windows / npmグローバルの順に確認する
  add_candidate(vim.fn.exepath("codex.cmd"))
  if vim.env.NVM_SYMLINK and vim.env.NVM_SYMLINK ~= "" then
    add_candidate(vim.fs.joinpath(vim.env.NVM_SYMLINK, "codex.cmd"))
  end
  -- この端末でPowerShellから存在を確認済みのnvm-windowsリンク先
  add_candidate("C:/nvm4w/nodejs/codex.cmd")
  if vim.env.APPDATA and vim.env.APPDATA ~= "" then
    add_candidate(vim.fs.joinpath(vim.env.APPDATA, "npm", "codex.cmd"))
  end
  for _, directory in ipairs(vim.split(vim.env.PATH or "", ";", { plain = true })) do
    if directory ~= "" then
      add_candidate(vim.fs.joinpath(directory, "codex.cmd"))
    end
  end

  for _, wrapper in ipairs(candidates) do
    if vim.fn.filereadable(wrapper) == 1 then
      -- cmd.exeにはWindows形式の区切り文字を渡す
      local windows_wrapper = wrapper:gsub("/", "\\")
      -- Sidekickが.exeを直接起動できることを利用し、cmd.exeへ引数を渡す
      return { command_shell, "/d", "/c", windows_wrapper }
    end
  end

  -- 実行ファイルがない場合は診断で未認識と表示し、成功を偽装しない
  return { "codex.cmd" }
end

local codex_command = resolve_codex_command()

-- 実際にSidekickへ渡しているCLIコマンドと実行可能判定を確認する
-- :AiCliStatus を実行すると、PATHやnpm配置先の違いをその場で切り分けられる
vim.api.nvim_create_user_command("AiCliStatus", function()
  local tools = require("sidekick.config").tools()
  for _, name in ipairs({ "antigravity", "claude", "codex" }) do
    local tool = tools[name]
    local cmd = tool and tool.cmd or {}
    local executable = cmd[1]
    local installed = executable and vim.fn.executable(executable) == 1 or false
    print(string.format("%s: executable=%s cmd=%s", name, tostring(installed), vim.inspect(cmd)))
    if name == "codex" and cmd[2] == "/d" and cmd[3] == "/c" then
      print(string.format("codex wrapper: readable=%s path=%s", tostring(vim.fn.filereadable(cmd[4]) == 1), cmd[4]))
    end
  end
end, { desc = "SidekickのAI CLI実行コマンドを診断する" })

-- Google Drive for desktopが同期するローカルのMarkdownフォルダーを使用する
-- Windowsの実際の同期パスは端末ごとに異なるため、NVIM_NOTES_DIRで指定する
-- 例: PowerShellで $env:NVIM_NOTES_DIR = 'G:\マイドライブ\NotesVault'
-- この機能はGoogle Drive APIを使用せず、ノートは通常のMarkdownファイルとして保存される
local notes_directory = vim.env.NVIM_NOTES_DIR or ""
if notes_directory ~= "" then
  notes_directory = vim.fs.normalize(vim.fn.expand(notes_directory))
end
local notes_available = notes_directory ~= "" and vim.fn.isdirectory(notes_directory) == 1

local function get_notes_directory()
  if notes_directory == "" then
    vim.notify("NVIM_NOTES_DIRが未設定です。Google Driveのノートフォルダーを指定してください。", vim.log.levels.WARN)
    return nil
  end
  if vim.fn.isdirectory(notes_directory) ~= 1 then
    vim.notify("ノートフォルダーが見つかりません: " .. notes_directory, vim.log.levels.WARN)
    return nil
  end
  return notes_directory
end

-- プロジェクトの作業ディレクトリを変更せず、同期フォルダーのホームノートを開く
vim.api.nvim_create_user_command("NotesOpen", function()
  local directory = get_notes_directory()
  if not directory then
    return
  end
  local home = vim.fs.joinpath(directory, "Home.md")
  vim.cmd("edit " .. vim.fn.fnameescape(home))
end, { desc = "Google Driveのホームノートを開く" })

-- ノートツリーに切り替える前のプロジェクトディレクトリを保持する
-- vim.fn.getcwd()はnvim-treeのルート切り替えでは変更しない
local project_tree_directory = vim.fs.normalize(vim.fn.getcwd())

local function open_tree_at(directory)
  -- ツリーが表示中でも、change_rootで確実に表示先を切り替える
  local tree = require("nvim-tree.api").tree
  tree.open()
  tree.change_root(directory)
end

-- 作業ディレクトリを変更せず、NotesVaultをファイルツリーのルートとして開く
-- nvim-treeのツリーは共用のため、通常のファイルツリーとは表示先を切り替える
vim.api.nvim_create_user_command("NotesTree", function()
  local directory = get_notes_directory()
  if not directory then
    return
  end

  local current_directory = vim.fs.normalize(vim.fn.getcwd())
  if current_directory ~= directory and vim.fn.isdirectory(current_directory) == 1 then
    project_tree_directory = current_directory
  end

  open_tree_at(directory)
end, { desc = "Google Driveのノートをツリーで開く" })

-- ノートツリーへ切り替える前に開いていた開発プロジェクトのツリーへ戻る
vim.api.nvim_create_user_command("ProjectTree", function()
  local directory = project_tree_directory
  if directory == notes_directory or vim.fn.isdirectory(directory) ~= 1 then
    directory = vim.fs.normalize(vim.fn.getcwd())
  end

  if directory == notes_directory or vim.fn.isdirectory(directory) ~= 1 then
    vim.notify("プロジェクトフォルダーが見つかりません。作業ディレクトリを確認してください。", vim.log.levels.WARN)
    return
  end

  open_tree_at(directory)
end, { desc = "開発プロジェクトのファイルツリーに戻る" })

vim.api.nvim_create_user_command("NotesStatus", function()
  print("NVIM_NOTES_DIR: " .. (notes_directory ~= "" and notes_directory or "(未設定)"))
  print("ノートフォルダー: " .. (vim.fn.isdirectory(notes_directory) == 1 and "利用可能" or "未検出"))
  print("ripgrep: " .. (vim.fn.executable("rg") == 1 and "利用可能" or "未検出"))
  print("obsidian.nvim: " .. (notes_available and "有効（起動時）" or "無効（ノートフォルダー未設定）"))
end, { desc = "Google Driveノートの設定と依存ツールを確認する" })

map("n", "<leader>no", "<Cmd>NotesOpen<CR>", { desc = "Google Driveのノートを開く" })
map("n", "<leader>ne", "<Cmd>NotesTree<CR>", { desc = "Google Driveのノート一覧をツリーで開く" })
map("n", "<leader>er", "<Cmd>ProjectTree<CR>", { desc = "開発プロジェクトのファイルツリーに戻る" })

-- 開発ツール共用パネル。通常のターミナルとLazyGitはNeovimの端末バッファー、
-- AIはSidekickのセッションを使用する。表示だけを切り替え、ジョブは停止しない
-- Alt+1..5で直接選択、Alt+0で非表示。いずれもNORMAL/Terminalモード共通
local panel = {}
do
  local api = vim.api
  local items = {
    { name = "terminal", label = "Terminal" },
    { name = "claude", label = "Claude", ai = true },
    { name = "codex", label = "Codex", ai = true },
    { name = "antigravity", label = "Antigravity", ai = true },
    { name = "git", label = "LazyGit" },
  }
  local by_name = {}
  for _, item in ipairs(items) do by_name[item.name] = item end

  local native_sessions, ai_sessions, last_ai, git_roots = {}, {}, {}, {}
  local panel_height
  local leaving = false
  local function is_leaving()
    -- v:exitingは通常v:null。VimLeavePre以降は終了コードが入る
    return leaving or (vim.v.exiting ~= nil and vim.v.exiting ~= vim.NIL) or vim.v.dying > 0
  end
  local function warn(message) vim.notify(message, vim.log.levels.WARN) end
  local function directory(path)
    return vim.fs.normalize(vim.fn.fnamemodify(path or vim.fn.getcwd(), ":p"))
  end
  local function path_key(path)
    local normalized = directory(path)
    return vim.fn.has("win32") == 1 and normalized:lower() or normalized
  end
  local function session_key(name, cwd) return name .. "\n" .. path_key(cwd) end
  local function desired_height()
    return math.max(3, math.min(panel_height or math.floor(vim.o.lines * 0.4), vim.o.lines - 8))
  end
  local function valid_window(win) return win and api.nvim_win_is_valid(win) end
  local function valid_buffer(buf) return buf and api.nvim_buf_is_valid(buf) end
  local function window(session)
    if valid_window(session.win) and valid_buffer(session.buf)
        and api.nvim_win_get_buf(session.win) == session.buf then
      return session.win
    end
  end
  local function running(session)
    if session.backend == "terminal" and session.tool then
      return not session.closed and session:is_running()
    end
    return session.job and vim.fn.jobwait({ session.job }, 0)[1] == -1
  end
  local function name_of(session) return session.tool and session.tool.name or session.name end
  local function all_sessions()
    local result = {}
    for _, session in pairs(native_sessions) do result[#result + 1] = session end
    for session in pairs(ai_sessions) do
      if session.closed then ai_sessions[session] = nil else result[#result + 1] = session end
    end
    return result
  end
  local function visible_session()
    local tab = api.nvim_get_current_tabpage()
    for _, session in ipairs(all_sessions()) do
      local win = window(session)
      if win and api.nvim_win_get_tabpage(win) == tab then return session end
    end
  end
  local function remember_height(session)
    local win = window(session)
    if win then panel_height = api.nvim_win_get_height(win) end
  end
  local function hide_session(session, remember)
    if is_leaving() then return end
    local win = window(session)
    if not win then return end
    if remember then remember_height(session) end
    local tab = api.nvim_win_get_tabpage(win)
    local ordinary = 0
    for _, other in ipairs(api.nvim_tabpage_list_wins(tab)) do
      if api.nvim_win_get_config(other).relative == "" then ordinary = ordinary + 1 end
    end
    if ordinary == 1 then
      api.nvim_win_call(win, function() vim.cmd("aboveleft new") end)
    end
    if session.tool then
      -- Sidekickのhideは端末のプロセスを停止しない
      session:hide()
    else
      api.nvim_win_hide(win)
      session.win = nil
    end
  end
  local function hide_others(keep)
    -- 共用パネルを別タブへ移動した場合も、古い表示だけを閉じる
    local tab = api.nvim_get_current_tabpage()
    for _, session in ipairs(all_sessions()) do
      local win = window(session)
      if win and (session ~= keep or api.nvim_win_get_tabpage(win) ~= tab) then
        hide_session(session, true)
      end
    end
  end
  local function find_ai(name, cwd)
    local fallback
    for session in pairs(ai_sessions) do
      if not session.closed and name_of(session) == name and path_key(session.cwd) == path_key(cwd) then
        if running(session) then return session end
        fallback = session
      end
    end
    return fallback
  end
  local function native_running(name, cwd)
    local session = native_sessions[session_key(name, cwd)]
    return session and running(session)
  end
  local function ai_running(name, cwd)
    local session = find_ai(name, cwd)
    return session and running(session)
  end
  local function refresh_bar(session)
    if is_leaving() then return end
    local win = window(session)
    if not win then return end
    local parts = {}
    local workspace = session.workspace or session.cwd
    for index, item in ipairs(items) do
      local active = item.name == name_of(session)
      local tool_cwd = item.name == "git" and (git_roots[path_key(workspace)] or workspace) or workspace
      local is_running = (active and running(session)) or (item.ai and ai_running(item.name, tool_cwd))
          or (not item.ai and native_running(item.name, tool_cwd))
      -- * は同じ作業ディレクトリの起動中セッションを示す
      parts[#parts + 1] = (active and "%#TabLineSel#" or "%#TabLine#")
          .. "%" .. index .. "@v:lua.NvimToolPanelClick@ " .. index .. ":" .. item.label
          .. (is_running and "*" or "") .. " %T"
    end
    local bar = table.concat(parts) .. "%#WinBar#%=%0@v:lua.NvimToolPanelClick@ 0:Hide %T"
    -- Sidekickはフォーカス時にウィンドウ設定を再適用するため、optsにも保持する
    if session.tool then
      session.opts.wo = session.opts.wo or {}
      session.opts.wo.winbar = bar
    end
    vim.wo[win].winbar = bar
  end
  local function focus_session(session, focus)
    local win = window(session)
    if not win then return end
    refresh_bar(session)
    if focus ~= false then
      api.nvim_set_current_win(win)
      if running(session) then vim.cmd.startinsert() end
    end
  end
  local function launch_native(name, cwd, command, toggle, workspace)
    local key = session_key(name, cwd)
    local session = native_sessions[key]
    if session and running(session) and toggle and window(session)
        and api.nvim_win_get_tabpage(session.win) == api.nvim_get_current_tabpage() then
      hide_session(session, true)
      return
    end
    if session and not running(session) then
      hide_session(session, true)
      if valid_buffer(session.buf) then api.nvim_buf_delete(session.buf, { force = true }) end
      native_sessions[key] = nil
      session = nil
    end
    hide_others(session)
    if not session then
      local buf = api.nvim_create_buf(false, true)
      vim.bo[buf].bufhidden = "hide"
      vim.bo[buf].swapfile = false
      session = { name = name, cwd = cwd, buf = buf }
      native_sessions[key] = session
    end
    session.workspace = workspace or cwd
    if not window(session) then
      session.win = api.nvim_open_win(session.buf, true, { win = -1, split = "below", height = desired_height() })
      local wo = vim.wo[session.win]
      wo.number, wo.relativenumber, wo.signcolumn = false, false, "no"
      wo.cursorline, wo.spell, wo.list, wo.wrap = false, false, false, false
      wo.winfixheight = true
      if not session.job then
        -- argv形式を使用し、Windowsの空白を含むパスもシェル連結しない
        local ok, job = pcall(vim.fn.jobstart, command, { term = true, cwd = cwd })
        if not ok or job <= 0 then
          hide_session(session, false)
          native_sessions[key] = nil
          if valid_buffer(session.buf) then api.nvim_buf_delete(session.buf, { force = true }) end
          warn(by_name[name].label .. "の起動に失敗しました: " .. tostring(job))
          return
        end
        session.job = job
      end
    end
    focus_session(session, true)
    return session
  end
  local function shell_command()
    if vim.fn.has("win32") == 1 then
      for _, executable in ipairs({ "pwsh.exe", "powershell.exe" }) do
        local path = vim.fn.exepath(executable)
        if path ~= "" then return { path } end
      end
    end
    return { vim.o.shell }
  end
  local function launch_git(cwd)
    local exe = vim.fn.exepath("lazygit")
    if exe == "" then
      warn("LazyGit本体が見つかりません。wingetでJesseDuffield.lazygitを導入してください。")
      return
    end
    local ok, result = pcall(function()
      return vim.system({ "git", "-C", cwd, "rev-parse", "--show-toplevel" }, { text = true }):wait(3000)
    end)
    if not ok or result.code ~= 0 or vim.trim(result.stdout or "") == "" then
      warn("Gitリポジトリが見つかりません: " .. cwd)
      return
    end
    local root = directory(vim.trim(result.stdout))
    git_roots[path_key(cwd)] = root
    return launch_native("git", root, { exe }, false, cwd)
  end

  -- Sidekickの公開設定フック。セッション生成時に共用パネルの表示設定を適用する
  function panel.configure_ai(terminal)
    ai_sessions[terminal] = true
    terminal.opts.layout = "bottom"
    terminal.opts.split.height = desired_height()
    terminal.opts.bo = vim.tbl_extend("force", terminal.opts.bo or {}, { bufhidden = "hide" })
  end
  local function open_ai(name, cwd, focus)
    local config = require("sidekick.config")
    local tool = config.tools()[name]
    local command = tool and tool.cmd or {}
    if not command[1] or vim.fn.executable(command[1]) ~= 1
        or (name == "codex" and command[2] == "/d" and command[3] == "/c"
          and (not command[4] or vim.fn.filereadable(command[4]) ~= 1)) then
      warn(by_name[name].label .. "が見つかりません。:AiCliStatus で確認してください。")
      return
    end
    local session = find_ai(name, cwd)
    if session and not running(session) then
      hide_session(session, true)
      session:close()
      ai_sessions[session] = nil
      session = nil
    end
    -- 新規起動はSidekickのセッションにcwdを明示する。同名の別プロジェクトへ誤送信しない
    -- この部分だけSidekickのsessionモジュールを利用し、互換性がなければ警告して中断する
    local Session = require("sidekick.cli.session")
    if type(Session.setup) ~= "function" or type(Session.new) ~= "function" or type(Session.attach) ~= "function" then
      warn("SidekickのセッションAPIと互換性がありません。プラグインのバージョンを確認してください。")
      return
    end
    hide_others(session)
    if not session then
      Session.setup()
      session = Session.new({ tool = name, cwd = cwd, backend = "terminal" })
      session = Session.attach(session)
      ai_sessions[session] = true
    end
    if not running(session) then
      warn(by_name[name].label .. "の起動に失敗しました。端末の出力を確認してください。")
      return
    end
    session.opts.split.height = desired_height()
    session:show()
    last_ai[path_key(cwd)] = name
    if focus ~= false then session:focus() end
    refresh_bar(session)
    return session
  end
  local function safe_open_ai(name, cwd, focus)
    local ok, session = pcall(open_ai, name, cwd, focus)
    if not ok then warn("AIエージェントを開けません: " .. tostring(session)); return end
    return session
  end
  local function choose_ai(cwd, callback, choose_always)
    local selected = last_ai[path_key(cwd)]
    if selected and not choose_always then return callback(selected) end
    local config = require("sidekick.config").tools()
    local choices = {}
    for _, item in ipairs(items) do
      local tool = config[item.name]
      if item.ai and tool and tool.cmd and vim.fn.executable(tool.cmd[1]) == 1 then
        choices[#choices + 1] = item
      end
    end
    if #choices == 0 then warn("利用可能なAIエージェントがありません。:AiCliStatus で確認してください。"); return end
    vim.ui.select(choices, { prompt = "AIエージェントを選択", format_item = function(item) return item.label end },
      function(item) if item then callback(item.name) end end)
  end
  function panel.select(name, toggle)
    local cwd = directory()
    if name == "terminal" then return launch_native(name, cwd, shell_command(), toggle) end
    if name == "git" then return launch_git(cwd) end
    if by_name[name] and by_name[name].ai then return safe_open_ai(name, cwd, true) end
    warn("未対応の開発ツール: " .. tostring(name))
  end
  function panel.hide()
    local session = visible_session()
    if session then hide_session(session, true) end
  end
  function panel.ai_select()
    local cwd = directory()
    choose_ai(cwd, function(name) safe_open_ai(name, cwd, true) end, true)
  end
  function panel.ai_toggle()
    local cwd = directory()
    local session = visible_session()
    if session and session.tool and by_name[name_of(session)] and by_name[name_of(session)].ai then
      return hide_session(session, true)
    end
    choose_ai(cwd, function(name) safe_open_ai(name, cwd, true) end)
  end
  function panel.ai_close()
    local cwd = directory()
    local selected = last_ai[path_key(cwd)]
    local session = selected and find_ai(selected, cwd)
    if session then
      hide_session(session, true)
      session:close()
      ai_sessions[session] = nil
      last_ai[path_key(cwd)] = nil
    else
      warn("終了対象のAIセッションがありません。")
    end
  end
  local function send_text(cwd, text)
    if not text then return end
    choose_ai(cwd, function(name)
      local session = safe_open_ai(name, cwd, false)
      if session then
        -- セッションIDを指定し、通常のTerminalやGitには絶対に送らない
        require("sidekick.cli").send({ text = text, filter = { session = session.id }, focus = true })
      end
    end)
  end
  function panel.ai_send(message)
    local cwd = directory()
    -- ウィンドウを切り替える前に、編集ファイルやVisual選択のコンテキストを取得する
    local rendered, text = require("sidekick.cli").render({ msg = message })
    if not rendered or rendered == "" or not text then warn("AIへ送信する内容がありません。"); return end
    send_text(cwd, text)
  end
  function panel.ai_prompt()
    local cwd = directory()
    require("sidekick.cli").prompt(function(_, text) send_text(cwd, text) end)
  end

  -- Sidekick標準コマンドやプロンプト経由で表示した場合にも、他の共用パネルを閉じる
  local group = api.nvim_create_augroup("UserToolPanel", { clear = true })
  -- 終了処理中にパネルを開き直したり、終了済みジョブを参照したりしない
  -- QuitPreは終了が取り消される場合もあるので、確定後のVimLeavePreで停止する
  api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function() leaving = true end,
  })
  api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
    group = group,
    callback = function(event)
      if is_leaving() then return end
      local buf = event.buf
      vim.schedule(function()
        if is_leaving() then return end
        for _, session in ipairs(all_sessions()) do
          local win = window(session)
          if session.buf == buf and win and api.nvim_win_get_tabpage(win) == api.nvim_get_current_tabpage() then
            hide_others(session)
            local item = by_name[name_of(session)]
            if item and item.ai then last_ai[path_key(session.cwd)] = item.name end
            refresh_bar(session)
            break
          end
        end
      end)
    end,
  })
  api.nvim_create_autocmd("TermClose", {
    group = group,
    callback = function(event)
      if is_leaving() then return end
      local buf = event.buf
      local status = vim.v.event.status
      vim.schedule(function()
        if is_leaving() then return end
        for key, session in pairs(native_sessions) do
          if session.buf == buf then
            hide_session(session, true)
            native_sessions[key] = nil
            if valid_buffer(buf) then api.nvim_buf_delete(buf, { force = true }) end
            if status and status ~= 0 then warn(by_name[session.name].label .. "が終了しました（終了コード: " .. status .. "）") end
            break
          end
        end
        for _, session in ipairs(all_sessions()) do refresh_bar(session) end
      end)
    end,
  })
  -- :wqallは稼働中の端末があるとE948になる場合がある
  -- ファイルの保存と終了を分け、保存に失敗した場合は終了しない
  api.nvim_create_user_command("SaveQuitAll", function(args)
    local ok, err = pcall(vim.cmd, args.bang and "wall!" or "wall")
    if not ok then warn("保存に失敗したため終了しません: " .. tostring(err)); return end
    for _, buf in ipairs(api.nvim_list_bufs()) do
      if api.nvim_buf_is_loaded(buf) and vim.bo[buf].modified then
        local kind = vim.bo[buf].buftype
        if kind == "" or kind == "acwrite" then
          warn("未保存のバッファーがあるため終了しません: " .. api.nvim_buf_get_name(buf))
          return
        end
      end
    end
    vim.cmd("confirm qall")
  end, { bang = true, desc = "全ファイルを保存してNeovimを終了する" })

  -- コマンドラインの先頭で単独入力した短縮形だけを置換する
  -- 検索、コマンド引数、コマンドラインウィンドウ、プラグイン内部の:quitには影響しない
  vim.cmd([[cnoreabbrev <expr> q (getcmdtype() ==# ':' && getcmdline() ==# 'q' && getcmdwintype() ==# '' ? 'qall' : 'q')]])
  vim.cmd([[cnoreabbrev <expr> wq (getcmdtype() ==# ':' && getcmdline() ==# 'wq' && getcmdwintype() ==# '' ? 'SaveQuitAll' : 'wq')]])

  api.nvim_create_user_command("ToolPanel", function(args)
    if args.args == "hide" then panel.hide() else panel.select(args.args) end
  end, { nargs = 1, complete = function() return { "terminal", "claude", "codex", "antigravity", "git", "hide" } end,
    desc = "開発ツール共用パネルを切り替える" })
  api.nvim_create_user_command("ToolPanelStatus", function()
    print("Project cwd: " .. directory())
    local visible = 0
    for _, session in ipairs(all_sessions()) do
      local win = window(session)
      if win then visible = visible + 1 end
      print(string.format("%s | running=%s | visible=%s | cwd=%s", name_of(session),
        tostring(not not running(session)), tostring(not not win), session.cwd))
    end
    print("Visible tool panels: " .. visible)
  end, { desc = "共用パネルのセッションと表示状態を確認" })
  api.nvim_create_user_command("ToggleTerm", function() panel.select("terminal", true) end, { desc = "共用ターミナルの開閉" })
  api.nvim_create_user_command("LazyGit", function() panel.select("git") end, { desc = "共用パネルでLazyGitを開く" })
  for index, item in ipairs(items) do
    local command = "<Cmd>ToolPanel " .. item.name .. "<CR>"
    map("n", "<M-" .. index .. ">", command, { silent = true, desc = item.label .. "を表示" })
    map("t", "<M-" .. index .. ">", "<C-\\><C-n>" .. command, { silent = true, desc = item.label .. "を表示" })
  end
  map("n", "<M-0>", "<Cmd>ToolPanel hide<CR>", { silent = true, desc = "開発ツールパネルを隠す" })
  map("t", "<M-0>", "<C-\\><C-n><Cmd>ToolPanel hide<CR>", { silent = true, desc = "開発ツールパネルを隠す" })
  -- Winbarのタブクリックでも、同じ切り替え処理を利用する
  _G.NvimToolPanelClick = function(index)
    if is_leaving() then return end
    vim.schedule(function()
      if is_leaving() then return end
      vim.cmd.stopinsert()
      if index == 0 then panel.hide() elseif items[index] then panel.select(items[index].name) end
    end)
  end
  map("n", "<leader>tt", "<Cmd>ToggleTerm<CR>", { desc = "共用ターミナルの開閉" })
  map("n", "<leader>gg", "<Cmd>LazyGit<CR>", { desc = "共用パネルでLazyGitを開く" })
end

require("lazy").setup({
  { "tomasr/molokai", lazy = false, priority = 1000,
    config = function()
      vim.cmd.colorscheme("molokai")
    end,
  },
  { "itchyny/lightline.vim" },
  -- 常時表示のファイルツリー。開いているファイルやGit状態を追跡する
  {
    "nvim-tree/nvim-tree.lua",
    lazy = false,
    config = function()
      require("nvim-tree").setup({
        view = {
          width = 34,
          side = "left",
          preserve_window_proportions = true,
        },
        sync_root_with_cwd = true,
        update_focused_file = {
          enable = true,
          update_root = false,
        },
        tab = {
          sync = { open = true, close = true },
        },
        actions = {
          open_file = { quit_on_open = false },
        },
        git = {
          enable = true,
          show_on_dirs = true,
        },
        filters = {
          git_ignored = true,
        },
        modified = { enable = true },
        renderer = {
          highlight_git = "name",
          highlight_opened_files = "name",
          highlight_modified = "name",
          icons = {
            -- Nerd FontがなくてもGit状態を判別できるように文字記号を使用する
            show = {
              file = false,
              folder = false,
              folder_arrow = false,
              git = true,
              modified = true,
            },
            glyphs = {
              modified = "*",
              git = {
                unstaged = "M",
                staged = "S",
                unmerged = "!",
                renamed = "R",
                untracked = "?",
                deleted = "D",
                ignored = "I",
              },
            },
          },
        },
      })
    end,
  },
  -- VSCodeの行単位のGit変更表示に相当する機能
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup({
        on_attach = function(bufnr)
          local gs = require("gitsigns")
          local function git_map(lhs, rhs, desc)
            map("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
          end

          git_map("]c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              gs.nav_hunk("next")
            end
          end, "次のGit変更へ")

          git_map("[c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              gs.nav_hunk("prev")
            end
          end, "前のGit変更へ")

          git_map("<leader>gp", gs.preview_hunk, "変更箇所をプレビュー")
          git_map("<leader>gb", function()
            gs.blame_line({ full = true })
          end, "現在行のGit Blame")
          git_map("<leader>gB", gs.toggle_current_line_blame, "行単位のGit Blameを切り替える")
        end,
      })
    end,
  },
  { "tpope/vim-fugitive" },
  { "kylechui/nvim-surround", config = function()
      require("nvim-surround").setup()
    end,
  },
  { "mg979/vim-visual-multi" },
  { "andymass/vim-matchup" },
  { "mattn/emmet-vim" },

  -- VSCodeのクイックオープンとファイル横断検索に相当する機能
  {
    "nvim-telescope/telescope.nvim",
    -- Neovim 0.11.3～0.11.6は互換性のある旧系列を使用する
    version = vim.fn.has("nvim-0.11.7") == 1 and "0.2.*" or "0.1.9",
    cmd = "Telescope",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      defaults = {
        path_display = { "truncate" },
        layout_strategy = "horizontal",
        layout_config = {
          horizontal = { preview_width = 0.55 },
          width = 0.92,
          height = 0.84,
        },
        file_ignore_patterns = { "%.git/", "node_modules/", "%.venv/", "%.next/" },
      },
      pickers = {
        find_files = { hidden = true },
      },
    },
    keys = {
      { "<C-p>", function() require("telescope.builtin").find_files() end, desc = "ファイルをクイックオープン" },
      { "<leader>sf", function() require("telescope.builtin").find_files() end, desc = "ファイル名を検索" },
      { "<leader>sg", function() require("telescope.builtin").live_grep() end, desc = "プロジェクト全体を検索" },
      { "<leader>sc", function() require("telescope.builtin").current_buffer_fuzzy_find() end, desc = "現在のファイルを検索" },
      { "<leader>sw", function() require("telescope.builtin").grep_string() end, desc = "カーソル位置の単語を横断検索" },
      { "<leader>sb", function() require("telescope.builtin").buffers() end, desc = "開いているファイルを検索" },
      { "<leader>so", function() require("telescope.builtin").oldfiles() end, desc = "最近開いたファイルを検索" },
      { "<leader>sh", function() require("telescope.builtin").help_tags() end, desc = "ヘルプを検索" },
    },
  },

  -- VSCodeのワークスペース全体置換に相当する機能
  {
    "MagicDuck/grug-far.nvim",
    cmd = { "GrugFar", "GrugFarWithin" },
    opts = {},
    keys = {
      {
        "<leader>sr",
        function() require("grug-far").open() end,
        mode = { "n", "x" },
        desc = "プロジェクト全体を検索・置換",
      },
    },
  },

  -- Gitの変更一覧・差分表示・ファイル履歴
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<Cmd>DiffviewOpen<CR>", desc = "Gitの差分一覧を開く" },
      { "<leader>gh", "<Cmd>DiffviewFileHistory %<CR>", desc = "現在のファイルのGit履歴" },
    },
  },

  -- VSCodeのエディタータブに相当するバッファー一覧
  {
    "akinsho/bufferline.nvim",
    version = "*",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        mode = "buffers",
        diagnostics = "nvim_lsp",
        show_buffer_icons = false,
        show_buffer_close_icons = false,
        show_close_icon = false,
        always_show_bufferline = true,
        separator_style = "thin",
        offsets = {
          {
            filetype = "NvimTree",
            text = "エクスプローラー",
            highlight = "Directory",
            separator = true,
          },
        },
      },
    },
    keys = {
      { "[b", "<Cmd>BufferLineCyclePrev<CR>", desc = "前のファイルへ切り替え" },
      { "]b", "<Cmd>BufferLineCycleNext<CR>", desc = "次のファイルへ切り替え" },
    },
  },

  -- VSCodeの問題パネルに相当する診断一覧
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<Cmd>Trouble diagnostics toggle<CR>", desc = "プロジェクトの診断一覧" },
      { "<leader>xb", "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "現在のファイルの診断一覧" },
    },
  },

  -- Leaderキーの後に使用可能な操作を一覧表示する
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 250,
      icons = { mappings = false },
      spec = {
        { "<leader>n", group = "Google Driveノート" },
        { "<leader>a", group = "AIエージェント" },
        { "<leader>g", group = "Git" },
        { "<leader>s", group = "検索・置換" },
        { "<leader>b", group = "バッファー" },
        { "<leader>x", group = "問題・診断" },
      },
    },
  },

  -- 括弧・引用符を自動で閉じる
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      check_ts = false,
      disable_filetype = { "TelescopePrompt", "grug-far" },
    },
  },

  -- Google Drive for desktopの同期フォルダーをObsidian互換のMarkdownノートとして管理する
  -- リンク/バックリンク、タグ、日次ノート、テンプレート、全文検索を提供する
  -- Driveを直接操作するのではなく、Windows上に同期されたローカルファイルを編集する
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*", -- 最新の安定リリースを使用する
    enabled = notes_available,
    lazy = false, -- ノートのリンク補完とLSPを開いた直後から利用できるようにする
    dependencies = { "nvim-telescope/telescope.nvim" },
    opts = {
      legacy_commands = false,
      workspaces = {
        { name = "google-drive", path = notes_directory },
      },
      picker = { name = "telescope.nvim" },
      link = {
        style = "wiki", -- [[ノート名]] 形式でリンクする
        format = "shortest",
        auto_update = false, -- 意図しない一括置換を避ける
      },
      daily_notes = {
        enabled = true,
        folder = "daily",
        date_format = "YYYY-MM-DD",
        default_tags = { "daily" },
        workdays_only = false,
      },
      templates = {
        folder = "templates",
        date_format = "%Y-%m-%d",
        time_format = "%H:%M",
      },
      -- インデックスはNeovimのキャッシュ領域に配置され、Drive上へ同期しない
      cache = { enabled = true },
    },
    keys = {
      { "<leader>nn", "<Cmd>Obsidian new<CR>", desc = "新しいノートを作成" },
      { "<leader>nd", "<Cmd>Obsidian today<CR>", desc = "今日の日次ノートを開く" },
      { "<leader>nf", "<Cmd>Obsidian quick_switch<CR>", desc = "ノートをタイトルから検索" },
      { "<leader>ns", "<Cmd>Obsidian search<CR>", desc = "ノート全文を検索" },
      { "<leader>nb", "<Cmd>Obsidian backlinks<CR>", desc = "現在のノートへのバックリンク" },
      { "<leader>nl", "<Cmd>Obsidian links<CR>", desc = "現在のノートのリンク一覧" },
      { "<leader>nt", "<Cmd>Obsidian tags<CR>", desc = "ノートのタグを検索" },
      { "<leader>np", "<Cmd>Obsidian new_from_template<CR>", desc = "テンプレートから新規ノート" },
      { "<leader>ni", "<Cmd>Obsidian follow_link<CR>", desc = "カーソル位置のノートリンクを開く" },
      { "<leader>nD", "<Cmd>Obsidian dailies<CR>", desc = "日次ノート一覧" },
    },
  },

  -- Antigravity CLI、Claude Code、Codexを下部の開発ツール共用パネルで操作する
  -- SidekickはCLIの起動・切り替えと編集対象のコンテキスト共有を担当する
  -- エージェント本体のインストール、認証、課金は各CLI側で別途行う
  {
    "folke/sidekick.nvim",
    -- ヘルスチェックを起動直後から使用できるよう、遅延読み込みを解除する
    lazy = false,
    dependencies = { "nvim-telescope/telescope.nvim" },
    opts = {
      -- Copilot LSPを利用した次の編集候補は導入しない（追加契約を前提にしない）
      nes = { enabled = false },
      cli = {
        -- 外部CLIによる保存済みファイルの更新をNeovim側へ通知する
        -- 編集中の未保存バッファーを強制上書きする設定ではない
        watch = true,
        picker = "telescope",
        -- Windows Terminalではtmux/zellijを要求せず、Neovimのターミナルで実行する
        mux = { enabled = false },
        win = {
          -- 共用パネルは下部固定。高さは切り替え時に共通化する
          layout = "bottom",
          config = panel.configure_ai,
          split = { width = 0, height = math.max(3, math.floor(vim.o.lines * 0.4)) },
        },
        tools = {
          -- Antigravity IDEの起動コマンドではなく、公式Antigravity CLI（agy）を利用する
          antigravity = { cmd = { "agy" } },
          -- Sidekickが用意しているCLI設定を使用する
          claude = { cmd = { claude_executable } },
          -- Windowsではcmd.exe経由でnpm版Codexの.cmdラッパーを起動する
          codex = { cmd = codex_command },
        },
        prompts = {
          explain_ja = "現在のコードについて、日本語で処理の流れと注意点を説明してください。\n{this}",
          review_ja = "次のファイルをレビューし、重大度順に問題点を挙げてください。変更は実行しないでください。\n{file}",
          diagnostics_ja = "次のファイルの診断を調べ、原因と修正案を説明してください。\n{file}\n{diagnostics}",
          tests_ja = "現在のコードに対するテスト設計を提案してください。既存テストや規約も確認してください。\n{this}",
        },
      },
    },
    keys = {
      {
        "<leader>aa",
        panel.ai_toggle,
        desc = "使用中のAIエージェント画面を開閉する",
      },
      {
        "<leader>as",
        panel.ai_select,
        desc = "インストール済みAIエージェントを選択する",
      },
      {
        "<leader>ag",
        function() panel.select("antigravity") end,
        desc = "Antigravity CLIを開く",
      },
      {
        "<leader>ac",
        function() panel.select("claude") end,
        desc = "Claude Codeを開く",
      },
      {
        "<leader>ao",
        function() panel.select("codex") end,
        desc = "Codex CLIを開く",
      },
      {
        "<leader>af",
        function() panel.ai_send("{file}") end,
        desc = "現在のファイルパスをAIへ送る",
      },
      {
        "<leader>av",
        function() panel.ai_send("{selection}") end,
        mode = "x",
        desc = "選択したコードをAIへ送る",
      },
      {
        "<leader>at",
        function() panel.ai_send("{this}") end,
        mode = { "n", "x" },
        desc = "現在のコード位置または選択範囲をAIへ送る",
      },
      {
        "<leader>ap",
        panel.ai_prompt,
        mode = { "n", "x" },
        desc = "AIへ送るプロンプトを選択する",
      },
      {
        "<leader>ad",
        panel.ai_close,
        desc = "AIエージェントのセッションを終了する",
      },
    },
  },

  -- LSPと外部ツールの管理。MasonのbinディレクトリをPATHへ追加する
  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = { PATH = "prepend" },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
  },

  -- LSPの補完候補、パス補完、スニペットを提供する。
  {
    "saghen/blink.cmp",
    version = "1.*", -- 互換性のあるv1系に固定し、開発中のv2を使用しない
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = { preset = "default" },
      completion = {
        documentation = { auto_show = true },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
    },
  },

  -- Python、TypeScript、TOML、YAML、Lua用のLSPを導入する
  {
    "mason-org/mason-lspconfig.nvim",
    lazy = false,
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    config = function()
      -- LSPの補完能力をblink.cmpと共有する
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("pyright", {
        settings = {
          python = {
            analysis = {
              typeCheckingMode = "basic",
              diagnosticMode = "openFilesOnly",
            },
          },
        },
      })

      -- init.lua内のvim APIをLuaの標準的なグローバルとして扱う
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = { library = { vim.env.VIMRUNTIME } },
            telemetry = { enable = false },
          },
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = { "pyright", "ts_ls", "taplo", "yamlls", "lua_ls" },
        automatic_enable = true,
      })
    end,
  },

  -- Linter・Formatter本体を起動時に不足分だけインストールする
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    lazy = false,
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = { "ruff", "eslint_d", "yamllint", "prettier", "stylua" },
      auto_update = false,
      run_on_start = true,
      start_delay = 1000,
    },
  },

  -- 保存前の自動整形。プロジェクトの設定ファイルを各ツールに解釈させる
  {
    "stevearc/conform.nvim",
    lazy = false,
    config = function()
      local conform = require("conform")
      conform.setup({
        formatters_by_ft = {
          python = { "ruff_format" },
          javascript = { "prettier" },
          javascriptreact = { "prettier" },
          typescript = { "prettier" },
          typescriptreact = { "prettier" },
          toml = { "taplo" },
          yaml = { "prettier" },
          lua = { "stylua" },
        },
        format_on_save = function(bufnr)
          -- 対象外のファイルには保存時の整形を適用しない
          local supported = {
            python = true,
            javascript = true,
            javascriptreact = true,
            typescript = true,
            typescriptreact = true,
            toml = true,
            yaml = true,
            lua = true,
          }
          if not supported[vim.bo[bufnr].filetype] then
            return nil
          end
          return { timeout_ms = 2000, lsp_format = "never" }
        end,
      })

      vim.api.nvim_create_user_command("Format", function()
        conform.format({ async = true, lsp_format = "never" })
      end, { desc = "現在のファイルをフォーマットする" })

      map({ "n", "x" }, "<leader>f", function()
        conform.format({ async = true, lsp_format = "never" })
      end, { desc = "手動でフォーマット" })
    end,
  },

  -- Ruff・ESLint・yamllintの診断をLSPの診断と併用する
  {
    "mfussenegger/nvim-lint",
    lazy = false,
    config = function()
      local lint = require("lint")
      local lint_group = vim.api.nvim_create_augroup("UserLanguageLint", { clear = true })
      local eslint_configs = {
        "eslint.config.js",
        "eslint.config.cjs",
        "eslint.config.mjs",
        "eslint.config.ts",
        "eslint.config.cts",
        "eslint.config.mts",
        ".eslintrc",
        ".eslintrc.js",
        ".eslintrc.cjs",
        ".eslintrc.json",
        ".eslintrc.yaml",
        ".eslintrc.yml",
      }

      local function has_eslint_config(bufnr)
        local filename = vim.api.nvim_buf_get_name(bufnr)
        if filename == "" then
          return false
        end
        return #vim.fs.find(eslint_configs, {
          path = vim.fs.dirname(filename),
          upward = true,
        }) > 0
      end

      local function run_linter(bufnr)
        if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].buftype ~= "" then
          return
        end

        local filetype = vim.bo[bufnr].filetype
        local commands = {
          python = "ruff",
          javascript = "eslint_d",
          javascriptreact = "eslint_d",
          typescript = "eslint_d",
          typescriptreact = "eslint_d",
          yaml = "yamllint",
        }
        local command = commands[filetype]
        if not command or vim.fn.executable(command) ~= 1 then
          return
        end
        -- ESLintはプロジェクトの設定がある場合のみ実行する
        if command == "eslint_d" and not has_eslint_config(bufnr) then
          return
        end

        vim.api.nvim_buf_call(bufnr, function()
          lint.try_lint({ command })
        end)
      end

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = lint_group,
        callback = function(event)
          run_linter(event.buf)
        end,
      })

      vim.api.nvim_create_user_command("Lint", function()
        run_linter(vim.api.nvim_get_current_buf())
      end, { desc = "現在のファイルのLintを実行する" })
    end,
  },

  -- Tree-sitterは0.11と0.12でAPIが異なるため、使用ブランチを切り替える
  -- パーサーの導入にはCコンパイラが必要で、0.12以降はtree-sitter CLIも必要
  {
    "nvim-treesitter/nvim-treesitter",
    branch = vim.fn.has("nvim-0.12") == 1 and "main" or "master",
    lazy = false,
    config = function()
      local parsers = {
        "python", "javascript", "typescript", "tsx", "toml", "yaml", "lua",
      }
      local has_compiler = vim.fn.executable("cc") == 1
        or vim.fn.executable("gcc") == 1
        or vim.fn.executable("clang") == 1
        or vim.fn.executable("cl") == 1

      if vim.fn.has("nvim-0.12") == 1 then
        local ts = require("nvim-treesitter")
        if has_compiler and vim.fn.executable("tree-sitter") == 1 then
          ts.install(parsers)
        end

        vim.api.nvim_create_autocmd("FileType", {
          pattern = {
            "python", "javascript", "javascriptreact", "typescript",
            "typescriptreact", "toml", "yaml", "lua",
          },
          callback = function(event)
            -- パーサー未導入なら従来の構文ハイライトへフォールバックする
            pcall(vim.treesitter.start, event.buf)
          end,
        })
      else
        require("nvim-treesitter.configs").setup({
          ensure_installed = has_compiler and parsers or {},
          highlight = { enable = true },
          indent = { enable = false },
        })
      end
    end,
  },
}, {
  install = { colorscheme = { "molokai", "habamax" } },
  checker = { enabled = false },
})

set_custom_highlights()

-- 言語別のインデント設定。旧.vimrcの共通設定は対象外のファイルに維持する
local language_indents = {
  python = 4,
  javascript = 2,
  javascriptreact = 2,
  typescript = 2,
  typescriptreact = 2,
  toml = 2,
  yaml = 2,
  lua = 2,
}

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = vim.tbl_keys(language_indents),
  callback = function(event)
    local width = language_indents[vim.bo[event.buf].filetype]
    if not width then
      return
    end

    local buffer = vim.bo[event.buf]
    buffer.expandtab = true
    buffer.tabstop = width
    buffer.shiftwidth = width
    buffer.softtabstop = width
    buffer.spell = false
  end,
})

-- 診断の表示形式を統一する
vim.diagnostic.config({
  virtual_text = { spacing = 2, source = "if_many" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded" },
})

-- LSPがアタッチされたバッファーにだけ操作用キーを設定する
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    local buffer_map = function(lhs, rhs, description)
      map("n", lhs, rhs, {
        buffer = event.buf,
        silent = true,
        desc = description,
      })
    end

    buffer_map("gd", vim.lsp.buf.definition, "定義へ移動")
    buffer_map("gD", vim.lsp.buf.declaration, "宣言へ移動")
    buffer_map("gR", vim.lsp.buf.references, "参照一覧を表示")
    buffer_map("K", vim.lsp.buf.hover, "シンボルの情報を表示")
    buffer_map("<leader>rn", vim.lsp.buf.rename, "シンボル名を変更")
    buffer_map("<leader>ca", vim.lsp.buf.code_action, "コードアクション")
    buffer_map("<leader>dd", function()
      vim.diagnostic.open_float({ scope = "cursor" })
    end, "カーソル位置の診断を表示")
    buffer_map("[d", function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, "前の診断へ移動")
    buffer_map("]d", function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, "次の診断へ移動")
  end,
})

-- ファイルツリーは起動時に常時表示し、編集中のファイルがあれば編集側にフォーカスを残す
map("n", "<leader>e", "<Cmd>NvimTreeToggle<CR>", { desc = "ファイルツリー表示の切り替え" })
map("n", "<leader>ef", "<Cmd>NvimTreeFindFile<CR>", { desc = "現在のファイルをツリーで選択" })
map("n", "<leader>gs", "<Cmd>LazyGit<CR>", { desc = "共用パネルでGitステータスを表示" })
map("n", "<leader>bd", "<Cmd>bdelete<CR>", { desc = "現在のファイルを閉じる" })
vim.api.nvim_create_user_command("Nt", "NvimTreeToggle", {})

vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  callback = function()
    local has_file_argument = vim.fn.argc() > 0
    vim.schedule(function()
      local ok, tree = pcall(require, "nvim-tree.api")
      if not ok then
        return
      end
      tree.tree.open({ focus = not has_file_argument, find_file = has_file_argument })
    end)
  end,
})

-- CLI自身がEscを使うため、すべてのターミナルでEsc連打を奪わない
-- ターミナルのノーマルモードへの移行はCtrl+\の後にCtrl+nを押す
-- SidekickペインではCtrl+qでノーマルモード、Ctrl+zで編集側へ戻れる

-- ツリーや検索UIにはスペルチェックを適用しない
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "NvimTree", "TelescopePrompt", "grug-far" },
  callback = function()
    vim.opt_local.spell = false
  end,
})
