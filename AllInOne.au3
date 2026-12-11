; =============================================================================
;  AllInOne 1.0.0
;  任務清單 ＋ 行程表 ＋ 視頻整理 ＋ 計算機（含答題測驗）
;  介面語言：繁體中文 / English / 日本語
;
;  檔案：AllInOne.au3
;  授權：MIT（完整條文見同目錄 LICENSE）
;
;  底層框架沿用 Reminder v1.0.2：
;    單一實例鎖、INI 直讀、TrayTip 系統通知、F11 全屏、檢視顯示／隱藏切換。
;
;  設計原則：
;    1. 單一檔案、無外部依賴、不連網、不寫登錄檔、不需管理員權限。
;    2. 任務資料沿用 目標資料.ini，結構與編碼完全不變，舊檔可直接讀。
;    3. 介面字串集中在三套語言表，切換語言只重設文字，不動任何資料。
;    4. 求值層、出題層、資料層、介面層各自獨立，介面只負責調度。
;
;  結構：
;    一、常數、三語字串表與全域變數
;    二、程式進入點與介面建立
;    三、檢視切換與語言
;    四、任務模組
;    五、行程表模組
;    六、視頻整理模組
;    七、計算機互動
;    八、表示式求值層
;    九、答題測驗層
;   十、鍵盤輸入與共用工具
; =============================================================================

#include <GUIConstantsEx.au3>
#include <WindowsConstants.au3>
#include <ListViewConstants.au3>
#include <GuiListView.au3>
#include <EditConstants.au3>
#include <ButtonConstants.au3>
#include <StaticConstants.au3>
#include <FileConstants.au3>
#include <Misc.au3>
#include <WinAPISysWin.au3>
#include <WinAPISysInternals.au3>
#include <WinAPIConstants.au3>

Opt("MustDeclareVars", 1)

; ─────────────────────────────────────────────────────────────────────────────
;  一、常數、三語字串表與全域變數
; ─────────────────────────────────────────────────────────────────────────────

Global Const $APP_NAME = "AllInOne"
Global Const $APP_VERSION = "1.0.0"
Global Const $FONT_UI = "Microsoft JhengHei UI"
Global Const $FONT_MONO = "Consolas"

; 顏色一律以 RGB 定義；GUICtrlSetBkColor 直接用，GUICtrlSetColor 經 _BGR()
Global Const $C_BG = 0xF3F5F9
Global Const $C_CARD = 0xFFFFFF
Global Const $C_SIDE = 0xEDF1F7
Global Const $C_SIDE_SEL = 0x2F6FB2
Global Const $C_ACCENT = 0x2F6FB2
Global Const $C_ACCENT_D = 0x255A91
Global Const $C_TEXT = 0x1F2A37
Global Const $C_MUTED = 0x6B7A90
Global Const $C_MUTED2 = 0x909090
Global Const $C_LINE = 0xC9D3DF
Global Const $C_DANGER = 0xC0392B
Global Const $C_OK = 0x1E7A45
Global Const $C_ERR = 0xC0392B
Global Const $C_KEY = 0xFFFFFF
Global Const $C_KEY_FN = 0xE7EDF7
Global Const $C_KEY_OP = 0xDCE7FB

; 版面常數
Global Const $SIDE_W = 160
Global Const $CONTENT_X = 184
Global Const $WIN_W = 920
Global Const $WIN_H = 660

; 語言索引
Global Const $LANG_ZH = 0
Global Const $LANG_EN = 1
Global Const $LANG_JA = 2
Global Const $S_APPTITLE = 0, $S_BRAND = 1, $S_BRANDSUB = 2
Global Const $S_NAVTASK = 3, $S_NAVPLAN = 4, $S_NAVVIDEO = 5, $S_NAVCALC = 6, $S_NAVSET = 7
Global Const $S_TASKTITLE = 8, $S_TASKSUB = 9, $S_NAMETAG = 10, $S_TIMETAG = 11, $S_TIMEHINT = 12
Global Const $S_ADD = 13, $S_COLNAME = 14, $S_COLTIME = 15, $S_COLSTATUS = 16, $S_DELETE = 17
Global Const $S_COUNTFMT = 18, $S_STPEND = 19, $S_STDONE = 20, $S_STMISS = 21
Global Const $S_MSG_NONAME = 22, $S_MSG_BADTIME = 23
Global Const $S_MSG_ADDN = 24, $S_MSG_ADDM = 25, $S_MSG_ADD = 26
Global Const $S_MSG_PICKTASK = 27, $S_MSG_DELTASK = 28
Global Const $S_NOTIF1 = 29, $S_NOTIF1B = 30, $S_NOTIFN = 31, $S_NOTIFNB = 32
Global Const $S_PLANTITLE = 33, $S_PLANSUB = 34, $S_DATETAG = 35, $S_PTIME = 36, $S_PITEM = 37
Global Const $S_PADD = 38, $S_PDEL = 39, $S_PTOGGLE = 40
Global Const $S_PCOLTIME = 41, $S_PCOLITEM = 42, $S_PCOLDONE = 43
Global Const $S_YES = 44, $S_NO = 45
Global Const $S_MSG_PICKPLAN = 46, $S_MSG_ADDPLAN = 47, $S_MSG_DELPLAN = 48, $S_MSG_TOGGLED = 49
Global Const $S_VIDTITLE = 50, $S_VIDSUB = 51, $S_VIDTITLETAG = 52, $S_VIDSTATUSTAG = 53
Global Const $S_VIDIDEATAG = 54, $S_VIDADD = 55, $S_VIDDEL = 56
Global Const $S_VIDCOL1 = 57, $S_VIDCOL2 = 58, $S_VIDCOL3 = 59
Global Const $S_STIDEA = 60, $S_STMAKING = 61, $S_STDONEV = 62, $S_STPUB = 63
Global Const $S_MSG_NOTITLE = 64, $S_MSG_NOIDEA = 65, $S_MSG_ADDVID = 66
Global Const $S_MSG_PICKVID = 67, $S_MSG_DELVID = 68, $S_VIDDETAIL = 69
Global Const $S_CALCTITLE = 70, $S_CALCSUB = 71, $S_TABCALC = 72, $S_TABQUIZ = 73
Global Const $S_DEG = 74, $S_RAD = 75
Global Const $S_QUIZTITLE = 76, $S_QUIZSUB = 77, $S_QUIZCOUNT = 78
Global Const $S_QUIZSTART = 79, $S_QUIZAGAIN = 80, $S_SUBMIT = 81
Global Const $S_NOTSTART = 82, $S_QUIZREADY = 83, $S_QUIZPROG = 84
Global Const $S_MSG_NOTSTART = 85, $S_MSG_NOANS = 86
Global Const $S_FBRIGHT = 87, $S_FBWRONG = 88
Global Const $S_STQSTART = 89, $S_STRIGHT = 90, $S_STWRONG = 91, $S_STQEND = 92
Global Const $S_QEND = 93, $S_QRESULT = 94, $S_QLINE1 = 95, $S_QLINE2 = 96, $S_QLINE3 = 97
Global Const $S_ANSRIGHT = 98, $S_ANSWRONG = 99, $S_ANSNONE = 100
Global Const $S_YOURANS = 101, $S_CORRECTANS = 102
Global Const $S_GA = 103, $S_GB = 104, $S_GC = 105, $S_GD = 106
Global Const $S_SETTITLE = 107, $S_SETSUB = 108, $S_LANGLABEL = 109
Global Const $S_LANGZH = 110, $S_LANGEN = 111, $S_LANGJA = 112, $S_SETHINT = 113
Global Const $S_ERR_EMPTY = 114, $S_ERR_DIV0 = 115, $S_ERR_BRACKET = 116, $S_ERR_CHAR = 117
Global Const $S_ERR_RANGE = 118, $S_ERR_TAN = 119, $S_ERR_ASIN = 120, $S_ERR_ACOS = 121
Global Const $S_ERR_SQRT = 122, $S_ERR_LN = 123, $S_ERR_LOG = 124
Global Const $S_ERR_FACTINT = 125, $S_ERR_FACTBIG = 126, $S_ERR_POW = 127
Global Const $S_ERR_INCOMPLETE = 128, $S_ERR_DOT = 129, $S_ERR_FUNCPAREN = 130
Global Const $S_ERR_POWARG = 131, $S_ERR_FUNC = 132
Global Const $S_STCLEARED = 133, $S_STLIMIT = 134, $S_STREADY = 135
Global Const $S_STCALCDONE = 136, $S_STCALCFAIL = 137, $S_MSG_RUNNING = 138
Global Const $S_MSG_NOPITEM = 139, $S_MSG_BADDATE = 140
Global Const $S_COUNTFMT_PLAN = 141
Global Const $S_COUNT = 142

; ---- 繁體中文 ----
Global $aZh[$S_COUNT] = [ _
    "AllInOne 1.0.0 ─ 任務・行程・視頻・計算機", _
    "AllInOne", "任務 · 行程 · 視頻 · 計算", _
    "任務", "行程表", "視頻整理", "計算機", "設定", _
    "任務", "把要完成的事寫下來，設定時間，到點會用系統通知提醒你", _
    "任務名稱", "提醒時間", "24 小時制 HH:MM，留空 = 不提醒", _
    "新增任務", "任務名稱", "提醒時間", "狀態", "刪除任務", _
    "共 %s 個任務", "待提醒", "已提醒", "已錯過", _
    "請先輸入任務名稱。", "提醒時間格式不正確，請用 HH:MM（例如 14:30），或留空不提醒。", _
    "已新增任務：「%s」（未設定提醒時間）", _
    "已新增任務：「%s」，提醒時間 %s 已過，本次不提醒。", _
    "已新增任務：「%s」，將於 %s 提醒。", _
    "請先選取要刪除的任務。", "已刪除任務。", _
    "任務提醒：%s", "時間到！現在 %s（設定 %s）", _
    "任務提醒：%s 個任務時間到", "現在 %s：%s", _
    "行程表", "填今天要做什麼、幾點做，按時間排好", "日期", "時間", "要做的事", _
    "新增行程", "刪除", "標記完成／未完成", _
    "時間", "事項", "完成", "是", "否", _
    "請先選取一筆行程。", "已新增行程。", "已刪除行程。", "已更新完成狀態。", _
    "視頻整理", "記錄每支影片的標題與構想：怎麼想、打算怎麼做", _
    "視頻標題", "狀態", "構想（怎麼想、怎麼做）", _
    "新增標題檔案", "刪除", _
    "標題", "狀態", "建立日期", _
    "構思", "製作中", "已完成", "已發布", _
    "請先填寫視頻標題。", "請先填寫構想。", "已新增標題檔案。", _
    "請先選取一個標題檔案。", "已刪除標題檔案。", "構想內容", _
    "計算機", "按鍵或鍵盤皆可輸入，按 Enter 或 ＝ 求值", "計算機", "答題測驗", _
    "度數", "弧度", _
    "答題測驗", "系統自動出題，輸入答案後按 Enter 或「送出」", "題數", _
    "開始測驗", "重新出題", "送出", _
    "尚未開始", "按「開始測驗」產生題目", "第 %s / %s 題", _
    "尚未開始測驗，請先按「開始測驗」。", "請先輸入答案", _
    "正確！", "答錯了，正確答案是 %s", _
    "測驗開始，共 %s 題。輸入答案後按 Enter 或「送出」。", _
    "第 %s 題答對。", "第 %s 題答錯。", _
    "測驗結束：得分 %s（%s），可再按「重新出題」。", _
    "測驗結束", "測驗結果", _
    "題數：%s　答對：%s　答錯：%s", _
    "正確率：%s%%　得分：%s　等級：%s", "逐題對照：", _
    "正確", "錯誤", "（未作答）", "你的答案：", "正確答案：", _
    "優", "良", "及格", "待加強", _
    "設定", "介面語言，切換後立即生效", "語言", _
    "繁體中文", "English", "日本語", "語言只影響介面文字，不影響已儲存的任務、行程與視頻資料。", _
    "請先輸入算式", "不能除以零", "括號不配對，缺少右括號", "算式含無法辨識的字元", _
    "數值超出可顯示範圍", "tan 在 90 度（含 90＋180n）無定義", _
    "asin 的參數必須在 -1 到 1 之間", "acos 的參數必須在 -1 到 1 之間", _
    "sqrt 的參數不能是負數", "ln 的參數必須大於 0", "log 的參數必須大於 0", _
    "階乘只能用在非負整數", "階乘數值過大，最多支援 170!", "次方運算超出範圍", _
    "算式不完整，結尾缺少數字", "小數點格式錯誤", "函數後面缺少左括號", _
    "pow 需要兩個參數，以逗號分隔", "不支援的函數", _
    "已清除", "算式已達長度上限，請先清除或求值。", _
    "就緒　按鍵或鍵盤皆可輸入，按 Enter 或 ＝ 求值。", _
    "計算完成：%s", "計算失敗：%s", _
    "程式已經在執行中，請看工作列上既有的視窗。", _
    "請先填寫要做的事。", _
    "日期格式不正確，請用 YYYY-MM-DD（例如 2026-12-10）。", _
    "共 %s 筆行程" ]

; ---- English ----
Global $aEn[$S_COUNT] = [ _
    "AllInOne 1.0.0 - Tasks, Plans, Videos, Calculator", _
    "AllInOne", "Tasks · Plans · Videos · Calculator", _
    "Tasks", "Planner", "Videos", "Calculator", "Settings", _
    "Tasks", "Write down what needs doing, set a time, and get a desktop alert when it is due", _
    "Task name", "Remind at", "24-hour HH:MM, leave blank for no reminder", _
    "Add task", "Task name", "Remind at", "Status", "Delete task", _
    "%s task(s)", "Pending", "Notified", "Missed", _
    "Please enter a task name first.", "Invalid time format. Use HH:MM (for example 14:30), or leave it blank.", _
    "Task added: ""%s"" (no reminder set)", _
    "Task added: ""%s"". The time %s has already passed, so it will not ring today.", _
    "Task added: ""%s"". It will remind you at %s.", _
    "Please select a task to delete.", "Task deleted.", _
    "Task reminder: %s", "Time is up. It is now %s (set for %s)", _
    "Task reminder: %s tasks are due", "Now %s: %s", _
    "Planner", "Plan your day: what to do and when", "Date", "Time", "What to do", _
    "Add plan", "Delete", "Toggle done / not done", _
    "Time", "Item", "Done", "Yes", "No", _
    "Please select a plan item first.", "Plan added.", "Plan deleted.", "Done status updated.", _
    "Videos", "Keep a title and a concept note for every video you plan", _
    "Video title", "Status", "Concept (how you thought of it, how you will make it)", _
    "Add title file", "Delete", _
    "Title", "Status", "Created", _
    "Idea", "In progress", "Finished", "Published", _
    "Please enter a video title first.", "Please write the concept first.", "Title file added.", _
    "Please select a title file first.", "Title file deleted.", "Concept", _
    "Calculator", "Use the buttons or the keyboard; press Enter or = to evaluate", "Calculator", "Quiz", _
    "Degrees", "Radians", _
    "Quiz", "Questions are generated automatically. Type an answer and press Enter or Submit.", "Questions", _
    "Start quiz", "Restart", "Submit", _
    "Not started", "Press ""Start quiz"" to begin", "Question %s / %s", _
    "The quiz has not started yet. Press ""Start quiz"" first.", "Please enter an answer", _
    "Correct!", "Wrong. The correct answer is %s", _
    "Quiz started with %s questions. Press Enter or Submit after typing an answer.", _
    "Question %s is correct.", "Question %s is wrong.", _
    "Quiz finished: score %s (%s). Press ""Restart"" to try again.", _
    "Quiz finished", "Quiz result", _
    "Questions: %s   Correct: %s   Wrong: %s", _
    "Accuracy: %s%%   Score: %s   Grade: %s", "Answer review:", _
    "Correct", "Wrong", "(no answer)", "Your answer: ", "Correct answer: ", _
    "Excellent", "Good", "Pass", "Needs work", _
    "Settings", "Interface language. Changes apply immediately.", "Language", _
    "繁體中文", "English", "日本語", "Language only changes the interface text. Saved tasks, plans and videos are untouched.", _
    "Please enter an expression", "Cannot divide by zero", "Unmatched bracket, a closing bracket is missing", "The expression contains an unrecognised character", _
    "The value is too large to display", "tan is undefined at 90 degrees (and 90 + 180n)", _
    "asin needs an argument between -1 and 1", "acos needs an argument between -1 and 1", _
    "sqrt cannot take a negative number", "ln needs an argument greater than 0", "log needs an argument greater than 0", _
    "Factorial only works on non-negative integers", "Factorial is too large; 170! is the limit", "Power result is out of range", _
    "The expression is incomplete, a number is missing at the end", "Malformed decimal point", "A function is missing its opening bracket", _
    "pow needs two arguments separated by a comma", "Unsupported function", _
    "Cleared", "The expression has reached its length limit. Clear or evaluate it first.", _
    "Ready. Use the buttons or the keyboard; press Enter or = to evaluate.", _
    "Result: %s", "Failed: %s", _
    "The program is already running. Switch to its window on the taskbar.", _
    "Please write what you plan to do.", _
    "Invalid date. Use YYYY-MM-DD (for example 2026-12-10).", _
    "%s plan(s) in total" ]

; ---- 日本語 ----
Global $aJa[$S_COUNT] = [ _
    "AllInOne 1.0.0 ─ タスク・予定・動画・電卓", _
    "AllInOne", "タスク・予定・動画・計算", _
    "タスク", "予定表", "動画整理", "電卓", "設定", _
    "タスク", "やることを書き出して時刻を設定すると、その時刻にデスクトップ通知で知らせます", _
    "タスク名", "通知時刻", "24 時間制 HH:MM、空欄なら通知なし", _
    "タスクを追加", "タスク名", "通知時刻", "状態", "タスクを削除", _
    "全 %s 件", "通知待ち", "通知済み", "期限切れ", _
    "先にタスク名を入力してください。", "時刻の形式が正しくありません。HH:MM（例 14:30）で入力するか、空欄にしてください。", _
    "タスクを追加しました：「%s」（通知時刻なし）", _
    "タスクを追加しました：「%s」。時刻 %s は過ぎているため、今回は通知しません。", _
    "タスクを追加しました：「%s」。%s に通知します。", _
    "削除するタスクを選んでください。", "タスクを削除しました。", _
    "タスク通知：%s", "時刻になりました。現在 %s（設定 %s）", _
    "タスク通知：%s 件の時刻になりました", "現在 %s：%s", _
    "予定表", "今日やることと時刻を書き、時刻順に並べます", "日付", "時刻", "やること", _
    "予定を追加", "削除", "完了／未完了を切り替え", _
    "時刻", "内容", "完了", "はい", "いいえ", _
    "先に予定を選んでください。", "予定を追加しました。", "予定を削除しました。", "完了状態を更新しました。", _
    "動画整理", "動画ごとにタイトルと構想を残します：どう考えたか、どう作るか", _
    "動画タイトル", "状態", "構想（どう考えたか、どう作るか）", _
    "タイトルを追加", "削除", _
    "タイトル", "状態", "作成日", _
    "構想", "制作中", "完成", "公開済み", _
    "先に動画タイトルを入力してください。", "先に構想を入力してください。", "タイトルを追加しました。", _
    "先にタイトルを選んでください。", "タイトルを削除しました。", "構想の内容", _
    "電卓", "ボタンでもキーボードでも入力できます。Enter または ＝ で計算", "電卓", "計算テスト", _
    "度数法", "弧度法", _
    "計算テスト", "問題は自動で出ます。答えを入力して Enter または「送信」", "問題数", _
    "テスト開始", "やり直す", "送信", _
    "未開始", "「テスト開始」で問題を出します", "第 %s / %s 問", _
    "テストはまだ始まっていません。「テスト開始」を押してください。", "先に答えを入力してください", _
    "正解！", "不正解です。正しい答えは %s", _
    "テスト開始、全 %s 問。答えを入力して Enter または「送信」。", _
    "第 %s 問は正解です。", "第 %s 問は不正解です。", _
    "テスト終了：得点 %s（%s）。「やり直す」で再挑戦できます。", _
    "テスト終了", "テスト結果", _
    "問題数：%s　正解：%s　不正解：%s", _
    "正答率：%s%%　得点：%s　評価：%s", "各問の照合：", _
    "正解", "不正解", "（未回答）", "あなたの答え：", "正しい答え：", _
    "優", "良", "合格", "要復習", _
    "設定", "表示言語です。切り替えるとすぐ反映されます", "言語", _
    "繁體中文", "English", "日本語", "言語は画面の文字だけを変えます。保存済みのタスク・予定・動画は変わりません。", _
    "先に式を入力してください", "0 では割れません", "括弧が対応していません。閉じ括弧が足りません", "式に認識できない文字があります", _
    "数値が大きすぎて表示できません", "tan は 90 度（90＋180n を含む）で定義されません", _
    "asin の引数は -1 から 1 の範囲です", "acos の引数は -1 から 1 の範囲です", _
    "sqrt の引数に負の数は使えません", "ln の引数は 0 より大きい必要があります", "log の引数は 0 より大きい必要があります", _
    "階乗は 0 以上の整数だけに使えます", "階乗が大きすぎます。170! までです", "累乗の結果が範囲を超えました", _
    "式が不完全です。末尾に数値がありません", "小数点の書式が正しくありません", "関数の後に開き括弧がありません", _
    "pow にはカンマ区切りで 2 つの引数が必要です", "未対応の関数です", _
    "消去しました", "式が長さの上限に達しました。消去するか計算してください。", _
    "準備完了。ボタンでもキーボードでも入力できます。Enter または ＝ で計算。", _
    "計算完了：%s", "計算失敗：%s", _
    "プログラムはすでに実行中です。タスクバーのウィンドウを開いてください。", _
    "やることを入力してください。", _
    "日付の形式が正しくありません。YYYY-MM-DD（例 2026-12-10）で入力してください。", _
    "予定 %s 件" ]

; ---- 執行期狀態 ----
Global $hMain = 0
Global $g_iLang = $LANG_ZH
Global $iView = 0

Global $sDataFile = @ScriptDir & "\目標資料.ini"
Global $sPlanFile = @ScriptDir & "\行程資料.ini"
Global $sVideoFile = @ScriptDir & "\視頻資料.ini"
Global $sLangFile = @ScriptDir & "\語言設定.ini"

; 側欄與頁標題
Global $lblSideTitle = 0, $lblSideVer = 0, $lblDivider = 0, $lblPageTitle = 0
Global $aNavBtn[5]

; 各檢視的控件容器
Global $aV1[0], $aV2[0], $aV3[0], $aV4[0], $aV5[0]
Global $aCalcCtl[0], $aQuizCtl[0]

; 任務
Global $lblNameTitle = 0, $inpName = 0, $lblTimeTitle = 0, $inpTime = 0, $lblTimeHint = 0
Global $btnAdd = 0, $lblMsg = 0, $grpTasks = 0, $lstTasks = 0, $btnDelete = 0, $lblCount = 0
Global $iTaskCount = 0, $aTaskIds[0]

; 行程
Global $lblDateTitle = 0, $inpDate = 0, $lblPTimeTitle = 0, $inpPTime = 0
Global $lblPItemTitle = 0, $inpPItem = 0, $btnAddPlan = 0, $lblPlanMsg = 0
Global $grpPlans = 0, $lstPlans = 0, $btnDelPlan = 0, $btnTogglePlan = 0, $lblPlanCount = 0
Global $iPlanCount = 0, $aPlanIds[0], $aPlanDone[0]

; 視頻
Global $lblVTitle = 0, $inpVTitle = 0, $lblVStatus = 0, $cboVStatus = 0
Global $lblVIdea = 0, $edtVIdea = 0, $btnAddVideo = 0, $lblVMsg = 0
Global $grpVideos = 0, $lstVideos = 0, $btnDelVideo = 0, $lblVDetail = 0, $edtVDetail = 0
Global $iVideoCount = 0, $aVideoIds[0], $aVideoTitles[0]

; 設定
Global $lblLangTitle = 0, $radZh = 0, $radEn = 0, $radJa = 0, $lblLangHint = 0

; 計算機
Global $btnTabCalc = 0, $btnTabQuiz = 0, $inpExpr = 0, $lblResult = 0
Global $aFnBtn[14], $aFnTok[14]
Global $aKeyBtn[5][5], $aKeyTok[5][5]
Global $lblQCount = 0, $cboQCount = 0, $btnQStart = 0, $lblProgress = 0
Global $lblQuestion = 0, $inpAnswer = 0, $btnSubmit = 0, $lblFeedback = 0, $edtReport = 0
Global $bQuizView = False

; 全屏
Global $bFullscreen = False
Global $iPrevX = 0, $iPrevY = 0, $iPrevW = 0, $iPrevH = 0

; 計算機狀態
Global $g_sExpr = ""
Global $g_bDegrees = True

; 求值狀態
Global $g_sEvalSrc = ""
Global $g_iEvalPos = 1
Global $g_bEvalErr = False
Global $g_sEvalErrMsg = ""

; 答題狀態
Global Const $MAX_Q = 20
Global $g_bQuizOn = False
Global $g_iQCount = 0, $g_iQIdx = 0, $g_iQRight = 0
Global $aQShow[$MAX_Q + 1], $aQCalc[$MAX_Q + 1], $aQTruth[$MAX_Q + 1]
Global $aQUser[$MAX_Q + 1], $aQOk[$MAX_Q + 1], $aQAns[$MAX_Q + 1]

; 鍵盤對照（VK 代碼 → 動作代號）
Global $aKeyMap[29][2] = [ _
    ["30", "0"], ["31", "1"], ["32", "2"], ["33", "3"], ["34", "4"], _
    ["35", "5"], ["36", "6"], ["37", "7"], ["38", "8"], ["39", "9"], _
    ["60", "0"], ["61", "1"], ["62", "2"], ["63", "3"], ["64", "4"], _
    ["65", "5"], ["66", "6"], ["67", "7"], ["68", "8"], ["69", "9"], _
    ["6B", "+"], ["6D", "-"], ["BD", "-"], ["6A", "*"], ["6F", "/"], _
    ["BE", "."], ["0D", "="], ["08", "BS"], ["1B", "CLR"] ]
Global $aKeyDown[29]
; ─────────────────────────────────────────────────────────────────────────────
;  二、程式進入點與介面建立
; ─────────────────────────────────────────────────────────────────────────────

_Main()

Func _Main()
    ; 單一實例鎖：避免同時開兩份，各彈一次提醒又一起覆寫同一個資料檔
    If _Singleton($APP_NAME, 1) = 0 Then
        MsgBox(0x40, $APP_NAME, _L($S_MSG_RUNNING))
        Return
    EndIf

    TraySetToolTip($APP_NAME & " v" & $APP_VERSION)

    _LoadLang()

    ; 資料檔不存在就建骨架
    If Not FileExists($sDataFile) Then IniWrite($sDataFile, "設定", "NextID", "1")
    If Not FileExists($sPlanFile) Then IniWrite($sPlanFile, "設定", "NextID", "1")
    If Not FileExists($sVideoFile) Then IniWrite($sVideoFile, "設定", "NextID", "1")

    _CreateUI()
    _ApplyLang()
    _ShowView(1)
    GUISetState(@SW_SHOW, $hMain)

    AdlibRegister("_CheckReminders", 10000)
    AdlibRegister("_CheckF11", 200)
    AdlibRegister("_PollKeys", 90)

    ; 啟動先掃一次：今天已經過去、卻還掛著「待提醒」的任務不會再自己觸發
    _MarkMissedOnStart()

    Local $iMsg
    While 1
        $iMsg = GUIGetMsg()
        Switch $iMsg
            Case $GUI_EVENT_CLOSE
                ExitLoop
            Case $aNavBtn[0]
                _ShowView(1)
            Case $aNavBtn[1]
                _ShowView(2)
            Case $aNavBtn[2]
                _ShowView(3)
            Case $aNavBtn[3]
                _ShowView(4)
            Case $aNavBtn[4]
                _ShowView(5)
            Case $btnAdd
                _AddTask()
            Case $btnDelete
                _DeleteTask()
            Case $btnAddPlan
                _AddPlan()
            Case $btnDelPlan
                _DeletePlan()
            Case $btnTogglePlan
                _TogglePlan()
            Case $btnAddVideo
                _AddVideo()
            Case $btnDelVideo
                _DeleteVideo()
            Case $lstVideos
                _ShowVideoDetail()
            Case $btnTabCalc
                _ShowSub(False)
            Case $btnTabQuiz
                _ShowSub(True)
            Case $btnQStart
                _QuizStart()
            Case $btnSubmit
                _QuizSubmit()
            Case $radZh
                _SetLang($LANG_ZH)
            Case $radEn
                _SetLang($LANG_EN)
            Case $radJa
                _SetLang($LANG_JA)
            Case Else
                _CheckTokenButtons($iMsg)
        EndSwitch
    WEnd

    AdlibUnRegister("_CheckReminders")
    AdlibUnRegister("_CheckF11")
    AdlibUnRegister("_PollKeys")
    GUIDelete($hMain)
EndFunc   ;==>_Main

Func _CreateUI()
    Local $i, $r, $c

    $hMain = GUICreate($APP_NAME & " v" & $APP_VERSION, $WIN_W, $WIN_H)
    GUISetBkColor($C_BG, $hMain)
    GUISetFont(9, 400, 0, $FONT_UI)

    ; ───── 側欄 ─────
    $lblSideTitle = GUICtrlCreateLabel($APP_NAME, 18, 16, 124, 30)
    GUICtrlSetFont($lblSideTitle, 14, 700, 0, $FONT_UI)
    GUICtrlSetColor($lblSideTitle, _BGR($C_ACCENT))
    GUICtrlSetBkColor($lblSideTitle, $C_SIDE)

    For $i = 0 To 3
        $aNavBtn[$i] = GUICtrlCreateButton("", 12, 62 + $i * 48, 136, 42)
        GUICtrlSetFont($aNavBtn[$i], 11, 700, 0, $FONT_UI)
    Next
    $aNavBtn[4] = GUICtrlCreateButton("", 12, 586, 136, 42)
    GUICtrlSetFont($aNavBtn[4], 11, 700, 0, $FONT_UI)

    $lblSideVer = GUICtrlCreateLabel("v" & $APP_VERSION, 18, 628, 124, 18)
    GUICtrlSetFont($lblSideVer, 8.5, 400, 0, $FONT_UI)
    GUICtrlSetColor($lblSideVer, _BGR($C_MUTED2))
    GUICtrlSetBkColor($lblSideVer, $C_SIDE)

    $lblDivider = GUICtrlCreateLabel("", 160, 8, 1, 644, $SS_SUNKEN)

    ; 頁標題
    $lblPageTitle = GUICtrlCreateLabel("", $CONTENT_X, 18, 460, 30)
    GUICtrlSetFont($lblPageTitle, 15, 700, 0, $FONT_UI)
    GUICtrlSetColor($lblPageTitle, _BGR($C_TEXT))

    ; ───── 檢視一：任務 ─────
    $lblNameTitle = GUICtrlCreateLabel("", $CONTENT_X, 64, 86, 22)
    $inpName = GUICtrlCreateInput("", 270, 60, 280, 26)
    $lblTimeTitle = GUICtrlCreateLabel("", $CONTENT_X, 104, 86, 22)
    $inpTime = GUICtrlCreateInput("", 270, 100, 120, 26)
    $lblTimeHint = GUICtrlCreateLabel("", 400, 104, 340, 22)
    GUICtrlSetColor($lblTimeHint, _BGR($C_MUTED2))
    GUICtrlSetFont($lblTimeHint, 8.5, 400, 0, $FONT_UI)
    $btnAdd = GUICtrlCreateButton("", 270, 138, 120, 32)
    $lblMsg = GUICtrlCreateLabel("", $CONTENT_X, 182, 700, 44)
    $grpTasks = GUICtrlCreateGroup("", 176, 236, 712, 396)
    $lstTasks = GUICtrlCreateListView("", 190, 262, 684, 300, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS))
    _GUICtrlListView_SetExtendedListViewStyle($lstTasks, BitOR($LVS_EX_FULLROWSELECT, $LVS_EX_DOUBLEBUFFER))
    $btnDelete = GUICtrlCreateButton("", 190, 578, 120, 28)
    $lblCount = GUICtrlCreateLabel("", 560, 582, 200, 22)
    GUICtrlCreateGroup("", -99, -99, 1, 1)

    ; ───── 檢視二：行程表 ─────
    $lblDateTitle = GUICtrlCreateLabel("", $CONTENT_X, 44, 60, 22)
    $inpDate = GUICtrlCreateInput("", 246, 40, 110, 26)
    $lblPTimeTitle = GUICtrlCreateLabel("", 370, 44, 54, 22)
    $inpPTime = GUICtrlCreateInput("", 424, 40, 90, 26)
    $lblPItemTitle = GUICtrlCreateLabel("", 528, 44, 52, 22)
    $inpPItem = GUICtrlCreateInput("", 580, 40, 200, 26)
    $btnAddPlan = GUICtrlCreateButton("", $CONTENT_X, 80, 120, 30)
    $lblPlanMsg = GUICtrlCreateLabel("", 320, 84, 560, 22)
    $grpPlans = GUICtrlCreateGroup("", 176, 124, 712, 488)
    $lstPlans = GUICtrlCreateListView("", 190, 150, 684, 384, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS))
    _GUICtrlListView_SetExtendedListViewStyle($lstPlans, BitOR($LVS_EX_FULLROWSELECT, $LVS_EX_DOUBLEBUFFER))
    $btnDelPlan = GUICtrlCreateButton("", 190, 552, 100, 28)
    $btnTogglePlan = GUICtrlCreateButton("", 300, 552, 180, 28)
    $lblPlanCount = GUICtrlCreateLabel("", 500, 556, 200, 22)
    GUICtrlCreateGroup("", -99, -99, 1, 1)

    ; ───── 檢視三：視頻整理 ─────
    $lblVTitle = GUICtrlCreateLabel("", $CONTENT_X, 44, 160, 22)
    $inpVTitle = GUICtrlCreateInput("", $CONTENT_X, 64, 330, 26)
    $lblVStatus = GUICtrlCreateLabel("", 530, 44, 80, 22)
    $cboVStatus = GUICtrlCreateCombo("", 530, 64, 120, 200, 0x3)
    $btnAddVideo = GUICtrlCreateButton("", 668, 62, 130, 30)
    $lblVIdea = GUICtrlCreateLabel("", $CONTENT_X, 100, 400, 22)
    $edtVIdea = GUICtrlCreateEdit("", $CONTENT_X, 120, 700, 76, BitOR($ES_MULTILINE, $ES_WANTRETURN, $WS_VSCROLL))
    $grpVideos = GUICtrlCreateGroup("", 176, 208, 712, 196)
    $lstVideos = GUICtrlCreateListView("", 190, 234, 684, 112, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS))
    _GUICtrlListView_SetExtendedListViewStyle($lstVideos, BitOR($LVS_EX_FULLROWSELECT, $LVS_EX_DOUBLEBUFFER))
    $btnDelVideo = GUICtrlCreateButton("", 190, 356, 100, 28)
    GUICtrlCreateGroup("", -99, -99, 1, 1)
    $lblVDetail = GUICtrlCreateLabel("", $CONTENT_X, 414, 240, 22)
    $edtVDetail = GUICtrlCreateEdit("", $CONTENT_X, 434, 700, 140, BitOR($ES_MULTILINE, $ES_READONLY, $WS_VSCROLL))
    GUICtrlSetBkColor($edtVDetail, 0xFAFBFD)
    $lblVMsg = GUICtrlCreateLabel("", $CONTENT_X, 584, 700, 22)

    ; ───── 檢視四：計算機 ─────
    $btnTabCalc = GUICtrlCreateButton("", 660, 16, 106, 28)
    $btnTabQuiz = GUICtrlCreateButton("", 772, 16, 106, 28)
    GUICtrlSetFont($btnTabCalc, 9, 700, 0, $FONT_UI)
    GUICtrlSetFont($btnTabQuiz, 9, 400, 0, $FONT_UI)

    $inpExpr = GUICtrlCreateInput("", $CONTENT_X, 94, 700, 34, BitOR($ES_READONLY, $ES_RIGHT))
    GUICtrlSetFont($inpExpr, 14, 400, 0, $FONT_MONO)
    $lblResult = GUICtrlCreateLabel("0", $CONTENT_X, 132, 676, 48, BitOR($SS_RIGHT, $SS_CENTERIMAGE))
    GUICtrlSetFont($lblResult, 22, 700, 0, $FONT_MONO)
    GUICtrlSetColor($lblResult, _BGR($C_TEXT))

    Local $aFn[14] = ["sin", "cos", "tan", "asin", "acos", "atan", "DEG", "√", "abs", "ln", "log", "exp", "^", "!"]
    Local $aFnIns[14] = ["sin", "cos", "tan", "asin", "acos", "atan", "度數", "√", "abs", "ln", "log", "exp", "^", "!"]
    For $i = 0 To 13
        $aFnTok[$i] = $aFnIns[$i]
        $r = Int($i / 7)
        $c = Mod($i, 7)
        $aFnBtn[$i] = GUICtrlCreateButton($aFn[$i], $CONTENT_X + $c * 100, 182 + $r * 32, 94, 28)
        GUICtrlSetFont($aFnBtn[$i], 9, 400, 0, $FONT_UI)
        GUICtrlSetBkColor($aFnBtn[$i], $C_KEY_FN)
    Next
    GUICtrlSetBkColor($aFnBtn[6], $C_ACCENT)
    GUICtrlSetColor($aFnBtn[6], _BGR(0xFFFFFF))

    Local $aKey[5][5] = [ _
        ["C", "⌫", "(", ")", "÷"], _
        ["7", "8", "9", "%", "×"], _
        ["4", "5", "6", "π", "−"], _
        ["1", "2", "3", "e", "+"], _
        ["±", "0", ".", "＝", ""] ]
    For $r = 0 To 4
        For $c = 0 To 4
            $aKeyTok[$r][$c] = $aKey[$r][$c]
            If $aKey[$r][$c] = "" Then
                $aKeyBtn[$r][$c] = 0
            Else
                $aKeyBtn[$r][$c] = GUICtrlCreateButton($aKey[$r][$c], $CONTENT_X + $c * 140, 252 + $r * 60, 134, 54)
                GUICtrlSetFont($aKeyBtn[$r][$c], 14, 700, 0, $FONT_UI)
                GUICtrlSetBkColor($aKeyBtn[$r][$c], $C_KEY)
            EndIf
        Next
    Next
    ; 「＝」跨兩欄
    GUICtrlSetPos($aKeyBtn[4][3], $CONTENT_X + 3 * 140, 492, 274, 54)
    GUICtrlSetFont($aKeyBtn[4][3], 16, 700, 0, $FONT_UI)
    GUICtrlSetBkColor($aKeyBtn[4][3], $C_ACCENT)
    GUICtrlSetColor($aKeyBtn[4][3], _BGR(0xFFFFFF))
    GUICtrlSetBkColor($aKeyBtn[0][0], $C_KEY)
    GUICtrlSetColor($aKeyBtn[0][0], _BGR($C_ERR))
    For $c = 0 To 4
        GUICtrlSetBkColor($aKeyBtn[1][4], $C_KEY_OP)
        GUICtrlSetBkColor($aKeyBtn[2][4], $C_KEY_OP)
        GUICtrlSetBkColor($aKeyBtn[3][4], $C_KEY_OP)
        GUICtrlSetBkColor($aKeyBtn[0][4], $C_KEY_OP)
    Next

    ; 答題區
    $lblQCount = GUICtrlCreateLabel("", $CONTENT_X, 58, 52, 22)
    $cboQCount = GUICtrlCreateCombo("", 244, 54, 84, 200, 0x3)
    GUICtrlSetData($cboQCount, "5|10|20", "10")
    $btnQStart = GUICtrlCreateButton("", 336, 52, 120, 32)
    $lblProgress = GUICtrlCreateLabel("", 470, 60, 170, 20, $SS_RIGHT)
    GUICtrlSetColor($lblProgress, _BGR($C_MUTED))
    $lblQuestion = GUICtrlCreateLabel("", $CONTENT_X, 100, 700, 56, BitOR($SS_CENTER, $SS_CENTERIMAGE))
    GUICtrlSetFont($lblQuestion, 18, 700, 0, $FONT_UI)
    GUICtrlSetColor($lblQuestion, _BGR($C_TEXT))
    $inpAnswer = GUICtrlCreateInput("", $CONTENT_X, 170, 560, 34)
    GUICtrlSetFont($inpAnswer, 14, 400, 0, $FONT_MONO)
    $btnSubmit = GUICtrlCreateButton("", 752, 170, 120, 34)
    $lblFeedback = GUICtrlCreateLabel("", $CONTENT_X, 212, 700, 22)
    GUICtrlSetFont($lblFeedback, 9, 700, 0, $FONT_UI)
    GUICtrlSetColor($lblFeedback, _BGR($C_MUTED))
    $edtReport = GUICtrlCreateEdit("", $CONTENT_X, 242, 700, 340, BitOR($ES_MULTILINE, $ES_READONLY, $WS_VSCROLL))
    GUICtrlSetFont($edtReport, 9, 400, 0, $FONT_MONO)
    GUICtrlSetBkColor($edtReport, 0xFAFBFD)

    ; ───── 檢視五：設定 ─────
    $lblLangTitle = GUICtrlCreateLabel("", $CONTENT_X, 64, 300, 24)
    GUICtrlSetFont($lblLangTitle, 11, 700, 0, $FONT_UI)
    $radZh = GUICtrlCreateRadio("", $CONTENT_X, 104, 280, 26)
    $radEn = GUICtrlCreateRadio("", $CONTENT_X, 136, 280, 26)
    $radJa = GUICtrlCreateRadio("", $CONTENT_X, 168, 280, 26)
    GUICtrlSetFont($radZh, 11, 400, 0, $FONT_UI)
    GUICtrlSetFont($radEn, 11, 400, 0, $FONT_UI)
    GUICtrlSetFont($radJa, 11, 400, 0, $FONT_UI)
    $lblLangHint = GUICtrlCreateLabel("", $CONTENT_X, 214, 700, 50)
    GUICtrlSetColor($lblLangHint, _BGR($C_MUTED))

    ; ───── 登記容器 ─────
    _Reg($aV1, $lblPageTitle)
    _Reg($aV1, $lblNameTitle)
    _Reg($aV1, $inpName)
    _Reg($aV1, $lblTimeTitle)
    _Reg($aV1, $inpTime)
    _Reg($aV1, $lblTimeHint)
    _Reg($aV1, $btnAdd)
    _Reg($aV1, $lblMsg)
    _Reg($aV1, $grpTasks)
    _Reg($aV1, $lstTasks)
    _Reg($aV1, $btnDelete)
    _Reg($aV1, $lblCount)

    _Reg($aV2, $lblPageTitle)
    _Reg($aV2, $lblDateTitle)
    _Reg($aV2, $inpDate)
    _Reg($aV2, $lblPTimeTitle)
    _Reg($aV2, $inpPTime)
    _Reg($aV2, $lblPItemTitle)
    _Reg($aV2, $inpPItem)
    _Reg($aV2, $btnAddPlan)
    _Reg($aV2, $lblPlanMsg)
    _Reg($aV2, $grpPlans)
    _Reg($aV2, $lstPlans)
    _Reg($aV2, $btnDelPlan)
    _Reg($aV2, $btnTogglePlan)
    _Reg($aV2, $lblPlanCount)

    _Reg($aV3, $lblPageTitle)
    _Reg($aV3, $lblVTitle)
    _Reg($aV3, $inpVTitle)
    _Reg($aV3, $lblVStatus)
    _Reg($aV3, $cboVStatus)
    _Reg($aV3, $btnAddVideo)
    _Reg($aV3, $lblVIdea)
    _Reg($aV3, $edtVIdea)
    _Reg($aV3, $grpVideos)
    _Reg($aV3, $lstVideos)
    _Reg($aV3, $btnDelVideo)
    _Reg($aV3, $lblVDetail)
    _Reg($aV3, $edtVDetail)
    _Reg($aV3, $lblVMsg)

    _Reg($aV4, $lblPageTitle)
    _Reg($aV4, $btnTabCalc)
    _Reg($aV4, $btnTabQuiz)

    _Reg($aV5, $lblPageTitle)
    _Reg($aV5, $lblLangTitle)
    _Reg($aV5, $radZh)
    _Reg($aV5, $radEn)
    _Reg($aV5, $radJa)
    _Reg($aV5, $lblLangHint)

    _Reg($aCalcCtl, $inpExpr)
    _Reg($aCalcCtl, $lblResult)
    For $i = 0 To 13
        _Reg($aCalcCtl, $aFnBtn[$i])
    Next
    For $r = 0 To 4
        For $c = 0 To 4
            If $aKeyBtn[$r][$c] <> 0 Then _Reg($aCalcCtl, $aKeyBtn[$r][$c])
        Next
    Next

    _Reg($aQuizCtl, $lblQCount)
    _Reg($aQuizCtl, $cboQCount)
    _Reg($aQuizCtl, $btnQStart)
    _Reg($aQuizCtl, $lblProgress)
    _Reg($aQuizCtl, $lblQuestion)
    _Reg($aQuizCtl, $inpAnswer)
    _Reg($aQuizCtl, $btnSubmit)
    _Reg($aQuizCtl, $lblFeedback)
    _Reg($aQuizCtl, $edtReport)
EndFunc   ;==>_CreateUI

Func _Reg(ByRef $aArr, $id)
    Local $n = UBound($aArr)
    ReDim $aArr[$n + 1]
    $aArr[$n] = $id
EndFunc   ;==>_Reg
; ─────────────────────────────────────────────────────────────────────────────
;  三、檢視切換與語言
; ─────────────────────────────────────────────────────────────────────────────

Func _L($i)
    Switch $g_iLang
        Case $LANG_EN
            Return $aEn[$i]
        Case $LANG_JA
            Return $aJa[$i]
        Case Else
            Return $aZh[$i]
    EndSwitch
EndFunc   ;==>_L

Func _ShowView($iArg)
    Local $k
    $iView = $iArg

    For $k = 0 To UBound($aV1) - 1
        If $iView = 1 Then
            GUICtrlSetState($aV1[$k], $GUI_SHOW)
        Else
            GUICtrlSetState($aV1[$k], $GUI_HIDE)
        EndIf
    Next
    For $k = 0 To UBound($aV2) - 1
        If $iView = 2 Then
            GUICtrlSetState($aV2[$k], $GUI_SHOW)
        Else
            GUICtrlSetState($aV2[$k], $GUI_HIDE)
        EndIf
    Next
    For $k = 0 To UBound($aV3) - 1
        If $iView = 3 Then
            GUICtrlSetState($aV3[$k], $GUI_SHOW)
        Else
            GUICtrlSetState($aV3[$k], $GUI_HIDE)
        EndIf
    Next
    For $k = 0 To UBound($aV4) - 1
        If $iView = 4 Then
            GUICtrlSetState($aV4[$k], $GUI_SHOW)
        Else
            GUICtrlSetState($aV4[$k], $GUI_HIDE)
        EndIf
    Next
    For $k = 0 To UBound($aV5) - 1
        If $iView = 5 Then
            GUICtrlSetState($aV5[$k], $GUI_SHOW)
        Else
            GUICtrlSetState($aV5[$k], $GUI_HIDE)
        EndIf
    Next

    ; 頁標題被五個檢視共用，最後統一顯示
    GUICtrlSetState($lblPageTitle, $GUI_SHOW)

    ; 導覽按鈕選中態
    For $k = 0 To 4
        If $k = $iView - 1 Then
            GUICtrlSetBkColor($aNavBtn[$k], $C_ACCENT)
            GUICtrlSetColor($aNavBtn[$k], _BGR(0xFFFFFF))
        Else
            GUICtrlSetBkColor($aNavBtn[$k], $C_SIDE)
            GUICtrlSetColor($aNavBtn[$k], _BGR($C_TEXT))
        EndIf
    Next

    ; 頁標題文字
    Local $sT
    Switch $iView
        Case 1
            $sT = _L($S_TASKTITLE)
        Case 2
            $sT = _L($S_PLANTITLE)
        Case 3
            $sT = _L($S_VIDTITLE)
        Case 4
            $sT = _L($S_CALCTITLE)
        Case Else
            $sT = _L($S_SETTITLE)
    EndSwitch
    GUICtrlSetData($lblPageTitle, $sT)

    ; 計算機頁的兩塊（非計算機頁時這段會把兩塊一併隱藏）
    _ShowSub($bQuizView)

    ; 進頁時重讀資料
    If $iView = 1 Then _RefreshList()
    If $iView = 2 Then _RefreshPlans()
    If $iView = 3 Then _RefreshVideos()
EndFunc   ;==>_ShowView

; 計算機與答題兩塊共用同一檢視，這裡只切換顯示
Func _ShowSub($bQuiz)
    $bQuizView = $bQuiz
    Local $k

    For $k = 0 To UBound($aCalcCtl) - 1
        If $iView = 4 And Not $bQuiz Then
            GUICtrlSetState($aCalcCtl[$k], $GUI_SHOW)
        Else
            GUICtrlSetState($aCalcCtl[$k], $GUI_HIDE)
        EndIf
    Next
    For $k = 0 To UBound($aQuizCtl) - 1
        If $iView = 4 And $bQuiz Then
            GUICtrlSetState($aQuizCtl[$k], $GUI_SHOW)
        Else
            GUICtrlSetState($aQuizCtl[$k], $GUI_HIDE)
        EndIf
    Next

    If $bQuiz Then
        GUICtrlSetBkColor($btnTabCalc, $C_KEY_FN)
        GUICtrlSetColor($btnTabCalc, _BGR($C_TEXT))
        GUICtrlSetFont($btnTabCalc, 9, 400, 0, $FONT_UI)
        GUICtrlSetBkColor($btnTabQuiz, $C_ACCENT)
        GUICtrlSetColor($btnTabQuiz, _BGR(0xFFFFFF))
        GUICtrlSetFont($btnTabQuiz, 9, 700, 0, $FONT_UI)
    Else
        GUICtrlSetBkColor($btnTabCalc, $C_ACCENT)
        GUICtrlSetColor($btnTabCalc, _BGR(0xFFFFFF))
        GUICtrlSetFont($btnTabCalc, 9, 700, 0, $FONT_UI)
        GUICtrlSetBkColor($btnTabQuiz, $C_KEY_FN)
        GUICtrlSetColor($btnTabQuiz, _BGR($C_TEXT))
        GUICtrlSetFont($btnTabQuiz, 9, 400, 0, $FONT_UI)
    EndIf
EndFunc   ;==>_ShowSub

; 計算機按鈕（函數列與主鍵盤）被點擊時轉成動作
Func _CheckTokenButtons($id)
    If $id <= 0 Then Return
    Local $r, $c
    For $r = 0 To 13
        If $id = $aFnBtn[$r] Then
            _HandleToken($aFnTok[$r])
            Return
        EndIf
    Next
    For $r = 0 To 4
        For $c = 0 To 4
            If $aKeyBtn[$r][$c] <> 0 Then
                If $id = $aKeyBtn[$r][$c] Then
                    _HandleToken($aKeyTok[$r][$c])
                    Return
                EndIf
            EndIf
        Next
    Next
EndFunc   ;==>_CheckTokenButtons

Func _LoadLang()
    Local $s = IniRead($sLangFile, "設定", "Language", "")
    If $s = "" Then
        If Not FileExists($sLangFile) Then IniWrite($sLangFile, "設定", "Language", "zh-TW")
        $g_iLang = $LANG_ZH
        Return
    EndIf
    Switch StringLower(StringStripWS($s, 3))
        Case "zh-tw", "zh_tw", "zh"
            $g_iLang = $LANG_ZH
        Case "en", "en-us", "english"
            $g_iLang = $LANG_EN
        Case "ja", "jp", "japanese"
            $g_iLang = $LANG_JA
        Case Else
            $g_iLang = $LANG_ZH
            IniWrite($sLangFile, "設定", "Language", "zh-TW")
    EndSwitch
EndFunc   ;==>_LoadLang

Func _SaveLang()
    Local $s = "zh-TW"
    If $g_iLang = $LANG_EN Then $s = "en"
    If $g_iLang = $LANG_JA Then $s = "ja"
    IniWrite($sLangFile, "設定", "Language", $s)
EndFunc   ;==>_SaveLang

Func _SetLang($i)
    If $i = $g_iLang Then Return
    $g_iLang = $i
    _SaveLang()
    _ApplyLang()
    _ShowView($iView)
EndFunc   ;==>_SetLang

Func _ApplyLang()
    Local $sVKeep = _VidStatusIndex()
    WinSetTitle($hMain, "", $APP_NAME & " v" & $APP_VERSION)

    GUICtrlSetData($aNavBtn[0], _L($S_NAVTASK))
    GUICtrlSetData($aNavBtn[1], _L($S_NAVPLAN))
    GUICtrlSetData($aNavBtn[2], _L($S_NAVVIDEO))
    GUICtrlSetData($aNavBtn[3], _L($S_NAVCALC))
    GUICtrlSetData($aNavBtn[4], _L($S_NAVSET))

    ; 任務頁
    GUICtrlSetData($lblNameTitle, _L($S_NAMETAG))
    GUICtrlSetData($lblTimeTitle, _L($S_TIMETAG))
    GUICtrlSetData($lblTimeHint, _L($S_TIMEHINT))
    GUICtrlSetData($btnAdd, _L($S_ADD))
    GUICtrlSetData($btnDelete, _L($S_DELETE))
    GUICtrlSetData($grpTasks, _L($S_TASKTITLE))
    GUICtrlSetData($lblMsg, "")

    ; 行程頁
    GUICtrlSetData($lblDateTitle, _L($S_DATETAG))
    GUICtrlSetData($lblPTimeTitle, _L($S_PTIME))
    GUICtrlSetData($lblPItemTitle, _L($S_PITEM))
    GUICtrlSetData($btnAddPlan, _L($S_PADD))
    GUICtrlSetData($btnDelPlan, _L($S_PDEL))
    GUICtrlSetData($btnTogglePlan, _L($S_PTOGGLE))
    GUICtrlSetData($grpPlans, _L($S_PLANTITLE))
    GUICtrlSetData($lblPlanMsg, "")

    ; 視頻頁
    GUICtrlSetData($lblVTitle, _L($S_VIDTITLETAG))
    GUICtrlSetData($lblVStatus, _L($S_VIDSTATUSTAG))
    GUICtrlSetData($lblVIdea, _L($S_VIDIDEATAG))
    GUICtrlSetData($btnAddVideo, _L($S_VIDADD))
    GUICtrlSetData($btnDelVideo, _L($S_VIDDEL))
    GUICtrlSetData($lblVDetail, _L($S_VIDDETAIL))
    GUICtrlSetData($grpVideos, _L($S_VIDTITLE))
    GUICtrlSetData($lblVMsg, "")
    GUICtrlSetData($cboVStatus, _L($S_STIDEA) & "|" & _L($S_STMAKING) & "|" & _L($S_STDONEV) & "|" & _L($S_STPUB), _VidStatusText($sVKeep))

    ; 設定頁
    GUICtrlSetData($lblLangTitle, _L($S_LANGLABEL))
    GUICtrlSetData($radZh, _L($S_LANGZH))
    GUICtrlSetData($radEn, _L($S_LANGEN))
    GUICtrlSetData($radJa, _L($S_LANGJA))
    GUICtrlSetData($lblLangHint, _L($S_SETHINT))
    If $g_iLang = $LANG_EN Then
        GUICtrlSetState($radEn, $GUI_CHECKED)
    ElseIf $g_iLang = $LANG_JA Then
        GUICtrlSetState($radJa, $GUI_CHECKED)
    Else
        GUICtrlSetState($radZh, $GUI_CHECKED)
    EndIf

    ; 計算機頁
    GUICtrlSetData($btnTabCalc, _L($S_TABCALC))
    GUICtrlSetData($btnTabQuiz, _L($S_TABQUIZ))
    GUICtrlSetData($aFnBtn[6], _DegText())
    GUICtrlSetData($lblQCount, _L($S_QUIZCOUNT))
    GUICtrlSetData($btnQStart, _L($S_QUIZSTART))
    GUICtrlSetData($btnSubmit, _L($S_SUBMIT))
    If $g_bQuizOn Then GUICtrlSetData($btnQStart, _L($S_QUIZAGAIN))
    If $g_iQCount = 0 Then
        GUICtrlSetData($lblProgress, _L($S_NOTSTART))
        GUICtrlSetData($lblQuestion, _L($S_QUIZREADY))
    EndIf
EndFunc   ;==>_ApplyLang

Func _DegText()
    If $g_bDegrees Then Return _L($S_DEG)
    Return _L($S_RAD)
EndFunc   ;==>_DegText
; ─────────────────────────────────────────────────────────────────────────────
;  四、任務模組（沿用 目標資料.ini，結構不變）
; ─────────────────────────────────────────────────────────────────────────────

; 提醒時間正規化（合法回傳 HH:MM，不合法回傳空字串）
Func _NormalizeTime($sRaw)
    Local $s = StringStripWS($sRaw, 3)
    If $s = "" Then Return ""
    ; 全形數字與全形標點一律先轉半形，否則「０９：３０」會被判格式錯誤
    Local $aFull[10] = ["０", "１", "２", "３", "４", "５", "６", "７", "８", "９"]
    Local $i
    For $i = 0 To 9
        $s = StringReplace($s, $aFull[$i], String($i))
    Next
    $s = StringReplace($s, "．", ":")
    $s = StringReplace($s, ".", ":")
    $s = StringReplace($s, "：", ":")
    If StringRegExp($s, "^\d{1,2}:\d{1,2}$") = 0 Then Return ""
    Local $aParts = StringSplit($s, ":")
    Local $iH = Int($aParts[1])
    Local $iM = Int($aParts[2])
    If $iH > 23 Or $iM > 59 Then Return ""
    Return StringFormat("%02d:%02d", $iH, $iM)
EndFunc   ;==>_NormalizeTime

Func _StatusText($sRaw)
    Switch $sRaw
        Case "待提醒"
            Return _L($S_STPEND)
        Case "已提醒"
            Return _L($S_STDONE)
        Case "已錯過"
            Return _L($S_STMISS)
    EndSwitch
    Return $sRaw
EndFunc   ;==>_StatusText

Func _SetMsg($lbl, $sText, $bError)
    If $bError Then
        GUICtrlSetColor($lbl, _BGR($C_ERR))
    Else
        GUICtrlSetColor($lbl, _BGR($C_OK))
    EndIf
    GUICtrlSetData($lbl, $sText)
EndFunc   ;==>_SetMsg

; 清空清單並重建三欄
Func _ResetList($hLV, $s1, $s2, $s3, $w1, $w2, $w3)
    Local $iN = _GUICtrlListView_GetColumnCount($hLV)
    Local $i
    For $i = $iN - 1 To 0 Step -1
        _GUICtrlListView_DeleteColumn($hLV, $i)
    Next
    _GUICtrlListView_DeleteAllItems($hLV)
    _GUICtrlListView_AddColumn($hLV, $s1, $w1)
    _GUICtrlListView_AddColumn($hLV, $s2, $w2)
    _GUICtrlListView_AddColumn($hLV, $s3, $w3)
EndFunc   ;==>_ResetList

; 新增任務
Func _AddTask()
    Local $sName = StringStripWS(GUICtrlRead($inpName), 3)
    If $sName = "" Then
        _SetMsg($lblMsg, _L($S_MSG_NONAME), True)
        Return
    EndIf
    ; 半形 | 是 ListView 的欄位分隔符，直接寫入會讓清單欄位錯亂
    $sName = StringReplace($sName, "|", "｜")

    Local $sTimeRaw = StringStripWS(GUICtrlRead($inpTime), 3)
    Local $sTime = ""
    If $sTimeRaw <> "" Then
        $sTime = _NormalizeTime($sTimeRaw)
        If $sTime = "" Then
            _SetMsg($lblMsg, _L($S_MSG_BADTIME), True)
            Return
        EndIf
    EndIf

    ; 新增時若時間已過，記為「已錯過」，避免 10 秒內立刻誤彈提醒
    Local $sNow = StringFormat("%02d:%02d", Int(@HOUR), Int(@MIN))
    Local $sStatus = "待提醒"
    Local $bMissed = False
    If $sTime <> "" And $sTime < $sNow Then
        $sStatus = "已錯過"
        $bMissed = True
    EndIf

    Local $iNext = Int(IniRead($sDataFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $sSection = "Task_" & $iNext
    IniWrite($sDataFile, $sSection, "Name", $sName)
    IniWrite($sDataFile, $sSection, "Time", $sTime)
    IniWrite($sDataFile, $sSection, "Status", $sStatus)
    IniWrite($sDataFile, "設定", "NextID", $iNext + 1)

    GUICtrlSetData($inpName, "")
    GUICtrlSetData($inpTime, "")
    If $sTime = "" Then
        _SetMsg($lblMsg, StringReplace(_L($S_MSG_ADDN), "%s", $sName), False)
    ElseIf $bMissed Then
        _SetMsg($lblMsg, StringFormat(_L($S_MSG_ADDM), $sName, $sTime), False)
    Else
        _SetMsg($lblMsg, StringFormat(_L($S_MSG_ADD), $sName, $sTime), False)
    EndIf
    _RefreshList()
EndFunc   ;==>_AddTask

; 重新整理任務清單
Func _RefreshList()
    If $lstTasks = 0 Then Return
    _ResetList($lstTasks, _L($S_COLNAME), _L($S_COLTIME), _L($S_COLSTATUS), 320, 110, 110)

    ReDim $aTaskIds[0]
    $iTaskCount = 0
    Local $iNext = Int(IniRead($sDataFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $i, $sSection, $sName, $sTime, $sStatus
    For $i = 1 To $iNext - 1
        $sSection = "Task_" & $i
        $sName = IniRead($sDataFile, $sSection, "Name", "")
        If $sName = "" Then ContinueLoop
        $sTime = IniRead($sDataFile, $sSection, "Time", "")
        If $sTime = "" Then $sTime = "—"
        $sStatus = IniRead($sDataFile, $sSection, "Status", "待提醒")
        ReDim $aTaskIds[$iTaskCount + 1]
        $aTaskIds[$iTaskCount] = $sSection
        _GUICtrlListView_AddItem($lstTasks, $sName)
        _GUICtrlListView_AddSubItem($lstTasks, $iTaskCount, $sTime, 1)
        _GUICtrlListView_AddSubItem($lstTasks, $iTaskCount, _StatusText($sStatus), 2)
        $iTaskCount += 1
    Next
    GUICtrlSetData($lblCount, StringReplace(_L($S_COUNTFMT), "%s", $iTaskCount))
EndFunc   ;==>_RefreshList

; 刪除任務
Func _DeleteTask()
    Local $sSel = _GUICtrlListView_GetSelectedIndices($lstTasks)
    If $sSel = "" Then
        _SetMsg($lblMsg, _L($S_MSG_PICKTASK), True)
        Return
    EndIf
    Local $iItem = Int($sSel)
    If $iItem < 0 Or $iItem >= UBound($aTaskIds) Then Return
    Local $sSection = $aTaskIds[$iItem]
    If $sSection = "" Then Return
    IniDelete($sDataFile, $sSection)
    _SetMsg($lblMsg, _L($S_MSG_DELTASK), False)
    _RefreshList()
EndFunc   ;==>_DeleteTask

; 啟動掃描：把今天已過、仍掛待提醒的任務標為「已錯過」
Func _MarkMissedOnStart()
    Local $iNext = Int(IniRead($sDataFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $iNow = Int(@HOUR) * 60 + Int(@MIN)
    Local $iChanged = 0
    Local $i, $sSection, $sName, $sTime, $aParts, $iTask, $iDiff
    For $i = 1 To $iNext - 1
        $sSection = "Task_" & $i
        $sName = IniRead($sDataFile, $sSection, "Name", "")
        If $sName = "" Then ContinueLoop
        $sTime = IniRead($sDataFile, $sSection, "Time", "")
        If $sTime = "" Then ContinueLoop
        If IniRead($sDataFile, $sSection, "Status", "待提醒") <> "待提醒" Then ContinueLoop
        $aParts = StringSplit($sTime, ":")
        If $aParts[0] < 2 Then ContinueLoop
        $iTask = Int($aParts[1]) * 60 + Int($aParts[2])
        $iDiff = $iNow - $iTask
        ; 過 1 分鐘到 12 小時 → 今天的時間已經過了；超過 12 小時 → 視為今晚還沒到
        If $iDiff > 0 And $iDiff <= 720 Then
            IniWrite($sDataFile, $sSection, "Status", "已錯過")
            $iChanged += 1
        EndIf
    Next
    If $iChanged > 0 And $iView = 1 Then _RefreshList()
EndFunc   ;==>_MarkMissedOnStart

; 背景偵測提醒（每 10 秒）
Func _CheckReminders()
    If $hMain = 0 Then Return
    Local $iNext = Int(IniRead($sDataFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $sNow = StringFormat("%02d:%02d", Int(@HOUR), Int(@MIN))
    Local $aDueNames[0]
    Local $aDueTimes[0]
    Local $bChanged = False
    Local $i, $sSection, $sName, $sTime, $sStatus

    For $i = 1 To $iNext - 1
        $sSection = "Task_" & $i
        $sName = IniRead($sDataFile, $sSection, "Name", "")
        If $sName = "" Then ContinueLoop
        $sTime = IniRead($sDataFile, $sSection, "Time", "")
        $sStatus = IniRead($sDataFile, $sSection, "Status", "待提醒")
        If $sTime <> "" And $sStatus = "待提醒" And $sNow >= $sTime Then
            ReDim $aDueNames[UBound($aDueNames) + 1]
            ReDim $aDueTimes[UBound($aDueTimes) + 1]
            $aDueNames[UBound($aDueNames) - 1] = $sName
            $aDueTimes[UBound($aDueTimes) - 1] = $sTime
            IniWrite($sDataFile, $sSection, "Status", "已提醒")
            $bChanged = True
        EndIf
    Next

    If UBound($aDueNames) > 0 Then _FireNotification($aDueNames, $aDueTimes, $sNow)
    If $bChanged And $iView = 1 Then _RefreshList()
EndFunc   ;==>_CheckReminders

; 系統桌面通知（原生托盤通知，右下角系統彈窗，同進程、無外部依賴）
Func _FireNotification($aNames, $aTimes, $sNow)
    If UBound($aNames) = 1 Then
        TrayTip(StringReplace(_L($S_NOTIF1), "%s", $aNames[0]), _
            StringFormat(_L($S_NOTIF1B), $sNow, $aTimes[0]), 10, 1)
        Return
    EndIf
    ; 多個任務同時到點時合併為一則，避免後一則蓋掉前一則
    Local $sList = ""
    Local $i
    For $i = 0 To UBound($aNames) - 1
        If $sList <> "" Then $sList &= "、"
        $sList &= $aNames[$i]
    Next
    TrayTip(StringReplace(_L($S_NOTIFN), "%s", UBound($aNames)), _
        StringFormat(_L($S_NOTIFNB), $sNow, $sList), 10, 1)
EndFunc   ;==>_FireNotification

; ───── F11 全屏切換 ─────
Func _CheckF11()
    If _IsPressed("7A") And WinActive($hMain) Then
        _ToggleFullscreen()
        While _IsPressed("7A")
            Sleep(50)
        WEnd
    EndIf
EndFunc   ;==>_CheckF11

Func _ToggleFullscreen()
    Local $iStyle = _WinAPI_GetWindowLong($hMain, $GWL_STYLE)
    If Not $bFullscreen Then
        Local $aPos = WinGetPos($hMain)
        $iPrevX = $aPos[0]
        $iPrevY = $aPos[1]
        $iPrevW = $aPos[2]
        $iPrevH = $aPos[3]
        $iStyle = BitOR(BitAND($iStyle, BitNOT(BitOR($WS_CAPTION, $WS_THICKFRAME))), $WS_POPUP)
        _WinAPI_SetWindowLong($hMain, $GWL_STYLE, $iStyle)
        _WinAPI_SetWindowPos($hMain, 0, 0, 0, @DesktopWidth, @DesktopHeight, 0x0020)
        $bFullscreen = True
    Else
        ; 先清掉全屏時加上的 WS_POPUP，否則還原後可能變成無邊框視窗
        $iStyle = BitAND($iStyle, BitNOT($WS_POPUP))
        $iStyle = BitOR(BitOR($iStyle, $WS_CAPTION), $WS_THICKFRAME)
        _WinAPI_SetWindowLong($hMain, $GWL_STYLE, $iStyle)
        _WinAPI_SetWindowPos($hMain, 0, $iPrevX, $iPrevY, $iPrevW, $iPrevH, 0x0020)
        $bFullscreen = False
    EndIf
    GUISetState(@SW_SHOW, $hMain)
EndFunc   ;==>_ToggleFullscreen
; ─────────────────────────────────────────────────────────────────────────────
;  五、行程表模組（行程資料.ini）
; ─────────────────────────────────────────────────────────────────────────────

; 日期正規化：接受 2026-12-10、2026/12/10、20261210；空字串回傳今天
Func _NormDate($sRaw)
    Local $s = StringStripWS($sRaw, 3)
    If $s = "" Then Return @YEAR & "-" & @MON & "-" & @MDAY
    $s = StringReplace($s, "/", "-")
    $s = StringReplace($s, ".", "-")
    If StringRegExp($s, "^\d{4}-\d{1,2}-\d{1,2}$") Then
        Local $aP = StringSplit($s, "-")
        Local $iY = Int($aP[1]), $iM = Int($aP[2]), $iD = Int($aP[3])
        If $iM < 1 Or $iM > 12 Or $iD < 1 Or $iD > 31 Then Return "-1"
        Return StringFormat("%04d-%02d-%02d", $iY, $iM, $iD)
    EndIf
    If StringRegExp($s, "^\d{8}$") Then
        Return StringLeft($s, 4) & "-" & StringMid($s, 5, 2) & "-" & StringMid($s, 7, 2)
    EndIf
    Return "-1"
EndFunc   ;==>_NormDate

; 新增行程
Func _AddPlan()
    Local $sItem = StringStripWS(GUICtrlRead($inpPItem), 3)
    If $sItem = "" Then
        _SetMsg($lblPlanMsg, _L($S_MSG_NOPITEM), True)
        Return
    EndIf
    $sItem = StringReplace($sItem, "|", "｜")

    Local $sDate = _NormDate(GUICtrlRead($inpDate))
    If $sDate = "-1" Then
        _SetMsg($lblPlanMsg, _L($S_MSG_BADDATE), True)
        Return
    EndIf

    Local $sTime = _NormalizeTime(GUICtrlRead($inpPTime))
    If $sTime = "" Then
        _SetMsg($lblPlanMsg, _L($S_MSG_BADTIME), True)
        Return
    EndIf

    Local $iNext = Int(IniRead($sPlanFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $sSection = "Plan_" & $iNext
    IniWrite($sPlanFile, $sSection, "Date", $sDate)
    IniWrite($sPlanFile, $sSection, "Time", $sTime)
    IniWrite($sPlanFile, $sSection, "Name", $sItem)
    IniWrite($sPlanFile, $sSection, "Done", "0")
    IniWrite($sPlanFile, "設定", "NextID", $iNext + 1)

    GUICtrlSetData($inpPItem, "")
    GUICtrlSetData($inpPTime, "")
    _SetMsg($lblPlanMsg, _L($S_MSG_ADDPLAN), False)
    _RefreshPlans()
EndFunc   ;==>_AddPlan

; 重新整理行程清單（按日期＋時間升冪）
Func _RefreshPlans()
    If $lstPlans = 0 Then Return
    _ResetList($lstPlans, _L($S_PCOLTIME), _L($S_PCOLITEM), _L($S_PCOLDONE), 190, 400, 90)

    Local $aSec[512], $aKey[512], $aTime[512], $aName[512], $aDone[512], $aDate[512]
    Local $n = 0, $i, $j
    Local $iNext = Int(IniRead($sPlanFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $sSection, $sName
    For $i = 1 To $iNext - 1
        $sSection = "Plan_" & $i
        $sName = IniRead($sPlanFile, $sSection, "Name", "")
        If $sName = "" Then ContinueLoop
        $aSec[$n] = $sSection
        $aDate[$n] = IniRead($sPlanFile, $sSection, "Date", "")
        $aTime[$n] = IniRead($sPlanFile, $sSection, "Time", "")
        $aName[$n] = $sName
        $aDone[$n] = IniRead($sPlanFile, $sSection, "Done", "0")
        $aKey[$n] = $aDate[$n] & " " & $aTime[$n]
        $n += 1
    Next

    ; 插入排序
    Local $vKey, $vSec, $vTime, $vName, $vDone, $vDate
    For $i = 1 To $n - 1
        $vKey = $aKey[$i]
        $vSec = $aSec[$i]
        $vDate = $aDate[$i]
        $vTime = $aTime[$i]
        $vName = $aName[$i]
        $vDone = $aDone[$i]
        $j = $i - 1
        While $j >= 0 And $vKey < $aKey[$j]
            $aKey[$j + 1] = $aKey[$j]
            $aSec[$j + 1] = $aSec[$j]
            $aDate[$j + 1] = $aDate[$j]
            $aTime[$j + 1] = $aTime[$j]
            $aName[$j + 1] = $aName[$j]
            $aDone[$j + 1] = $aDone[$j]
            $j -= 1
        WEnd
        $aKey[$j + 1] = $vKey
        $aSec[$j + 1] = $vSec
        $aDate[$j + 1] = $vDate
        $aTime[$j + 1] = $vTime
        $aName[$j + 1] = $vName
        $aDone[$j + 1] = $vDone
    Next

    ReDim $aPlanIds[$n]
    ReDim $aPlanDone[$n]
    $iPlanCount = $n
    Local $sMark
    For $i = 0 To $n - 1
        $aPlanIds[$i] = $aSec[$i]
        $aPlanDone[$i] = $aDone[$i]
        If $aDone[$i] = "1" Then
            $sMark = _L($S_YES)
        Else
            $sMark = _L($S_NO)
        EndIf
        _GUICtrlListView_AddItem($lstPlans, $aDate[$i] & "  " & $aTime[$i])
        _GUICtrlListView_AddSubItem($lstPlans, $i, $aName[$i], 1)
        _GUICtrlListView_AddSubItem($lstPlans, $i, $sMark, 2)
    Next
    GUICtrlSetData($lblPlanCount, StringReplace(_L($S_COUNTFMT_PLAN), "%s", $n))
EndFunc   ;==>_RefreshPlans

Func _DeletePlan()
    Local $sSel = _GUICtrlListView_GetSelectedIndices($lstPlans)
    If $sSel = "" Then
        _SetMsg($lblPlanMsg, _L($S_MSG_PICKPLAN), True)
        Return
    EndIf
    Local $iItem = Int($sSel)
    If $iItem < 0 Or $iItem >= UBound($aPlanIds) Then Return
    IniDelete($sPlanFile, $aPlanIds[$iItem])
    _SetMsg($lblPlanMsg, _L($S_MSG_DELPLAN), False)
    _RefreshPlans()
EndFunc   ;==>_DeletePlan

Func _TogglePlan()
    Local $sSel = _GUICtrlListView_GetSelectedIndices($lstPlans)
    If $sSel = "" Then
        _SetMsg($lblPlanMsg, _L($S_MSG_PICKPLAN), True)
        Return
    EndIf
    Local $iItem = Int($sSel)
    If $iItem < 0 Or $iItem >= UBound($aPlanIds) Then Return
    If $aPlanDone[$iItem] = "1" Then
        IniWrite($sPlanFile, $aPlanIds[$iItem], "Done", "0")
    Else
        IniWrite($sPlanFile, $aPlanIds[$iItem], "Done", "1")
    EndIf
    _SetMsg($lblPlanMsg, _L($S_MSG_TOGGLED), False)
    _RefreshPlans()
EndFunc   ;==>_TogglePlan

; ─────────────────────────────────────────────────────────────────────────────
;  六、視頻整理模組（視頻資料.ini）
; ─────────────────────────────────────────────────────────────────────────────

; 狀態存 0..3，顯示時再翻成當前語言
Func _VidStatusText($sIdx)
    Switch $sIdx
        Case "1"
            Return _L($S_STMAKING)
        Case "2"
            Return _L($S_STDONEV)
        Case "3"
            Return _L($S_STPUB)
    EndSwitch
    Return _L($S_STIDEA)
EndFunc   ;==>_VidStatusText

Func _VidStatusIndex()
    Local $sSel = GUICtrlRead($cboVStatus)
    Local $i
    For $i = 0 To 3
        If $sSel = _VidStatusText(String($i)) Then Return String($i)
    Next
    Return "0"
EndFunc   ;==>_VidStatusIndex

Func _AddVideo()
    Local $sTitle = StringStripWS(GUICtrlRead($inpVTitle), 3)
    If $sTitle = "" Then
        _SetMsg($lblVMsg, _L($S_MSG_NOTITLE), True)
        Return
    EndIf
    $sTitle = StringReplace($sTitle, "|", "｜")

    Local $sIdea = GUICtrlRead($edtVIdea)
    If StringStripWS($sIdea, 3) = "" Then
        _SetMsg($lblVMsg, _L($S_MSG_NOIDEA), True)
        Return
    EndIf
    ; 多行內容在 INI 無法直存，換行轉義成 \n，半形 | 轉全形
    $sIdea = StringReplace($sIdea, @CRLF, "\n")
    $sIdea = StringReplace($sIdea, @LF, "\n")
    $sIdea = StringReplace($sIdea, @CR, "\n")
    $sIdea = StringReplace($sIdea, "|", "｜")

    Local $iNext = Int(IniRead($sVideoFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $sSection = "Video_" & $iNext
    IniWrite($sVideoFile, $sSection, "Title", $sTitle)
    IniWrite($sVideoFile, $sSection, "Status", _VidStatusIndex())
    IniWrite($sVideoFile, $sSection, "Date", @YEAR & "-" & @MON & "-" & @MDAY)
    IniWrite($sVideoFile, $sSection, "Idea", $sIdea)
    IniWrite($sVideoFile, "設定", "NextID", $iNext + 1)

    GUICtrlSetData($inpVTitle, "")
    GUICtrlSetData($edtVIdea, "")
    _SetMsg($lblVMsg, _L($S_MSG_ADDVID), False)
    _RefreshVideos()
EndFunc   ;==>_AddVideo

Func _RefreshVideos()
    If $lstVideos = 0 Then Return
    _ResetList($lstVideos, _L($S_VIDCOL1), _L($S_VIDCOL2), _L($S_VIDCOL3), 380, 150, 130)

    ReDim $aVideoIds[0]
    ReDim $aVideoTitles[0]
    $iVideoCount = 0
    Local $iNext = Int(IniRead($sVideoFile, "設定", "NextID", "1"))
    If $iNext < 1 Then $iNext = 1
    Local $i, $sSection, $sTitle
    For $i = 1 To $iNext - 1
        $sSection = "Video_" & $i
        $sTitle = IniRead($sVideoFile, $sSection, "Title", "")
        If $sTitle = "" Then ContinueLoop
        ReDim $aVideoIds[$iVideoCount + 1]
        ReDim $aVideoTitles[$iVideoCount + 1]
        $aVideoIds[$iVideoCount] = $sSection
        $aVideoTitles[$iVideoCount] = $sTitle
        _GUICtrlListView_AddItem($lstVideos, $sTitle)
        _GUICtrlListView_AddSubItem($lstVideos, $iVideoCount, _VidStatusText(IniRead($sVideoFile, $sSection, "Status", "0")), 1)
        _GUICtrlListView_AddSubItem($lstVideos, $iVideoCount, IniRead($sVideoFile, $sSection, "Date", ""), 2)
        $iVideoCount += 1
    Next
    GUICtrlSetData($edtVDetail, "")
EndFunc   ;==>_RefreshVideos

Func _ShowVideoDetail()
    Local $sSel = _GUICtrlListView_GetSelectedIndices($lstVideos)
    If $sSel = "" Then Return
    Local $iItem = Int($sSel)
    If $iItem < 0 Or $iItem >= UBound($aVideoIds) Then Return
    Local $sIdea = IniRead($sVideoFile, $aVideoIds[$iItem], "Idea", "")
    $sIdea = StringReplace($sIdea, "\n", @CRLF)
    GUICtrlSetData($edtVDetail, aVideoTitlesGet($iItem) & @CRLF & _Repeat("-", 40) & @CRLF & $sIdea)
EndFunc   ;==>_ShowVideoDetail

Func aVideoTitlesGet($i)
    If $i < 0 Or $i >= UBound($aVideoTitles) Then Return ""
    Return $aVideoTitles[$i]
EndFunc   ;==>aVideoTitlesGet

Func _DeleteVideo()
    Local $sSel = _GUICtrlListView_GetSelectedIndices($lstVideos)
    If $sSel = "" Then
        _SetMsg($lblVMsg, _L($S_MSG_PICKVID), True)
        Return
    EndIf
    Local $iItem = Int($sSel)
    If $iItem < 0 Or $iItem >= UBound($aVideoIds) Then Return
    IniDelete($sVideoFile, $aVideoIds[$iItem])
    _SetMsg($lblVMsg, _L($S_MSG_DELVID), False)
    _RefreshVideos()
EndFunc   ;==>_DeleteVideo
; ─────────────────────────────────────────────────────────────────────────────
;  七、計算機互動
; ─────────────────────────────────────────────────────────────────────────────

Func _HandleToken($sTok)
    Local $sAppend = ""

    Switch $sTok
        Case "C"
            $g_sExpr = ""
            _RefreshExpr()
            _SetResult("0", False)
            Return
        Case "⌫"
            If StringLen($g_sExpr) > 0 Then
                $g_sExpr = StringLeft($g_sExpr, StringLen($g_sExpr) - 1)
            EndIf
            _RefreshExpr()
            If $g_sExpr = "" Then
                _SetResult("0", False)
            Else
                _LivePreview()
            EndIf
            Return
        Case "±"
            _ToggleSign()
            _RefreshExpr()
            _LivePreview()
            Return
        Case "＝"
            _DoEquals()
            Return
        Case "度數"
            $g_bDegrees = Not $g_bDegrees
            GUICtrlSetData($aFnBtn[6], _DegText())
            _LivePreview()
            Return
        Case "("
            $sAppend = "("
        Case ")"
            $sAppend = ")"
        Case "%"
            $sAppend = "%"
        Case "π"
            $sAppend = "pi"
        Case "e"
            $sAppend = "e"
        Case "÷"
            $sAppend = "/"
        Case "×"
            $sAppend = "*"
        Case "−"
            $sAppend = "-"
        Case "+", "-", "*", "/", "^", "!"
            $sAppend = $sTok
        Case "sin", "cos", "tan", "asin", "acos", "atan", "abs", "ln", "log", "exp"
            $sAppend = $sTok & "("
        Case "√"
            $sAppend = "sqrt("
        Case "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "."
            $sAppend = $sTok
        Case Else
            Return
    EndSwitch

    If $sAppend <> "" Then
        If StringLen($g_sExpr) >= 80 Then
            _SetResult(_L($S_STLIMIT), True)
            Return
        EndIf
        $g_sExpr &= $sAppend
    EndIf

    _RefreshExpr()
    _LivePreview()
EndFunc   ;==>_HandleToken

Func _RefreshExpr()
    GUICtrlSetData($inpExpr, $g_sExpr)
EndFunc   ;==>_RefreshExpr

Func _LivePreview()
    Local $sErr, $v
    If $g_sExpr = "" Then
        _SetResult("0", False)
        Return
    EndIf
    If _Calc($g_sExpr, $sErr, $v) Then _SetResult(_FmtNum($v), False)
EndFunc   ;==>_LivePreview

Func _DoEquals()
    Local $sErr, $v
    If $g_sExpr = "" Then
        _SetResult(_L($S_ERR_EMPTY), True)
        Return
    EndIf
    If _Calc($g_sExpr, $sErr, $v) Then
        _SetResult(_FmtNum($v), False)
    Else
        _SetResult($sErr, True)
    EndIf
EndFunc   ;==>_DoEquals

Func _ToggleSign()
    If $g_sExpr = "" Then Return
    If StringLeft($g_sExpr, 2) = "-(" And StringRight($g_sExpr, 1) = ")" Then
        $g_sExpr = StringMid($g_sExpr, 3, StringLen($g_sExpr) - 3)
    Else
        $g_sExpr = "-(" & $g_sExpr & ")"
    EndIf
EndFunc   ;==>_ToggleSign

Func _SetResult($sText, $bError)
    Local $iLen = StringLen($sText)
    Local $iSize = 24
    Local $sFont = $FONT_MONO
    Local $iColor = $C_TEXT
    If $bError Then
        $iSize = 12
        $sFont = $FONT_UI
        $iColor = $C_ERR
    Else
        If $iLen > 22 Then
            $iSize = 13
        ElseIf $iLen > 15 Then
            $iSize = 17
        EndIf
    EndIf
    GUICtrlSetFont($lblResult, $iSize, 700, 0, $sFont)
    GUICtrlSetColor($lblResult, _BGR($iColor))
    GUICtrlSetData($lblResult, $sText)
EndFunc   ;==>_SetResult

; ─────────────────────────────────────────────────────────────────────────────
;  八、表示式求值層
; ─────────────────────────────────────────────────────────────────────────────

; 對外入口：成功回傳 True，值放在 $vOut；失敗回傳 False，原因放在 $sErrMsg
Func _Calc($sExpr, ByRef $sErrMsg, ByRef $vOut)
    Local $s = _NormalizeExpr($sExpr)
    $sErrMsg = ""
    If $s = "" Then
        $sErrMsg = _L($S_ERR_EMPTY)
        Return False
    EndIf

    $g_sEvalSrc = $s
    $g_iEvalPos = 1
    $g_bEvalErr = False
    $g_sEvalErrMsg = ""

    Local $aRes = _PExpr()
    If $g_bEvalErr Then
        $sErrMsg = $g_sEvalErrMsg
        Return False
    EndIf

    _PSkipSpace()
    If $g_iEvalPos <= StringLen($g_sEvalSrc) Then
        $sErrMsg = _L($S_ERR_CHAR)
        Return False
    EndIf

    If $aRes[1] Then $aRes[0] = $aRes[0] / 100
    If Abs($aRes[0]) > 1E15 Then
        $sErrMsg = _L($S_ERR_RANGE)
        Return False
    EndIf

    $vOut = $aRes[0]
    Return True
EndFunc   ;==>_Calc

Func _NormalizeExpr($sExpr)
    Local $s = StringStripWS($sExpr, 3)
    $s = StringReplace($s, "×", "*")
    $s = StringReplace($s, "÷", "/")
    $s = StringReplace($s, "−", "-")
    $s = StringReplace($s, "＋", "+")
    $s = StringReplace($s, "（", "(")
    $s = StringReplace($s, "）", ")")
    $s = StringReplace($s, "％", "%")
    $s = StringReplace($s, "０", "0")
    $s = StringReplace($s, "１", "1")
    $s = StringReplace($s, "２", "2")
    $s = StringReplace($s, "３", "3")
    $s = StringReplace($s, "４", "4")
    $s = StringReplace($s, "５", "5")
    $s = StringReplace($s, "６", "6")
    $s = StringReplace($s, "７", "7")
    $s = StringReplace($s, "８", "8")
    $s = StringReplace($s, "９", "9")
    Return $s
EndFunc   ;==>_NormalizeExpr

Func _PCur()
    If $g_iEvalPos > StringLen($g_sEvalSrc) Then Return ""
    Return StringMid($g_sEvalSrc, $g_iEvalPos, 1)
EndFunc   ;==>_PCur

Func _PSkipSpace()
    While $g_iEvalPos <= StringLen($g_sEvalSrc)
        If StringMid($g_sEvalSrc, $g_iEvalPos, 1) <> " " Then ExitLoop
        $g_iEvalPos += 1
    WEnd
EndFunc   ;==>_PSkipSpace

Func _PPeek()
    _PSkipSpace()
    Return _PCur()
EndFunc   ;==>_PPeek

Func _PErrArr($sMsg)
    $g_bEvalErr = True
    $g_sEvalErrMsg = $sMsg
    Local $a[2] = [0, False]
    Return $a
EndFunc   ;==>_PErrArr

Func _PArr($v, $bPercent)
    Local $a[2] = [$v, $bPercent]
    Return $a
EndFunc   ;==>_PArr

; 加減層（百分比的相對計算法在此處理）
Func _PExpr()
    Local $aLeft = _PTerm()
    If $g_bEvalErr Then Return $aLeft
    If $aLeft[1] Then
        $aLeft[0] = $aLeft[0] / 100
        $aLeft[1] = False
    EndIf

    Local $c, $aRight, $v
    While True
        $c = _PPeek()
        If $c = "+" Or $c = "-" Then
            $g_iEvalPos += 1
            $aRight = _PTerm()
            If $g_bEvalErr Then Return $aRight
            If $aRight[1] Then
                $v = $aLeft[0] * ($aRight[0] / 100)
            Else
                $v = $aRight[0]
            EndIf
            If $c = "+" Then
                $aLeft[0] = $aLeft[0] + $v
            Else
                $aLeft[0] = $aLeft[0] - $v
            EndIf
        Else
            ExitLoop
        EndIf
    WEnd

    If Abs($aLeft[0]) > 1E15 Then Return _PErrArr(_L($S_ERR_RANGE))
    Return $aLeft
EndFunc   ;==>_PExpr

; 乘除層
Func _PTerm()
    Local $aLeft = _PUnary()
    If $g_bEvalErr Then Return $aLeft

    ; 百分比旗標必須保留給加減層做「相對百分比」判斷，
    ; 只有在與 * / 結合時才即時換算成百分比數值。
    Local $c, $aRight
    While True
        $c = _PPeek()
        If $c = "*" Or $c = "/" Then
            If $aLeft[1] Then
                $aLeft[0] = $aLeft[0] / 100
                $aLeft[1] = False
            EndIf
            $g_iEvalPos += 1
            $aRight = _PUnary()
            If $g_bEvalErr Then Return $aRight
            If $aRight[1] Then $aRight[0] = $aRight[0] / 100
            If $c = "*" Then
                $aLeft[0] = $aLeft[0] * $aRight[0]
            Else
                If $aRight[0] = 0 Then Return _PErrArr(_L($S_ERR_DIV0))
                $aLeft[0] = $aLeft[0] / $aRight[0]
            EndIf
        Else
            ExitLoop
        EndIf
    WEnd

    If Abs($aLeft[0]) > 1E15 Then Return _PErrArr(_L($S_ERR_RANGE))
    Return $aLeft
EndFunc   ;==>_PTerm

; 一元正負號
Func _PUnary()
    Local $c = _PPeek()
    If $c = "-" Then
        $g_iEvalPos += 1
        Local $a = _PUnary()
        If $g_bEvalErr Then Return $a
        Return _PArr(- $a[0], $a[1])
    EndIf
    If $c = "+" Then
        $g_iEvalPos += 1
        Return _PUnary()
    EndIf
    Return _PPower()
EndFunc   ;==>_PUnary

; 次方（右結合）
Func _PPower()
    Local $aBase = _PPostfix()
    If $g_bEvalErr Then Return $aBase
    If _PPeek() = "^" Then
        $g_iEvalPos += 1
        Local $aExp = _PUnary()
        If $g_bEvalErr Then Return $aExp
        Local $vBase = $aBase[0]
        If $aBase[1] Then $vBase = $vBase / 100
        Local $v = $vBase ^ $aExp[0]
        If @error Then Return _PErrArr(_L($S_ERR_POW))
        If Abs($v) > 1E15 Then Return _PErrArr(_L($S_ERR_RANGE))
        Return _PArr($v, False)
    EndIf
    Return $aBase
EndFunc   ;==>_PPower

; 後置：階乘、百分比
Func _PPostfix()
    Local $a = _PPrimary()
    If $g_bEvalErr Then Return $a
    Local $c
    While True
        $c = _PPeek()
        If $c = "!" Then
            $g_iEvalPos += 1
            $a[0] = _Factorial($a[0])
            If $g_bEvalErr Then Return _PErrArr($g_sEvalErrMsg)
            $a[1] = False
        ElseIf $c = "%" Then
            $g_iEvalPos += 1
            $a[1] = True
        Else
            ExitLoop
        EndIf
    WEnd
    Return $a
EndFunc   ;==>_PPostfix

Func _PPrimary()
    Local $c = _PPeek()
    If $c = "" Then Return _PErrArr(_L($S_ERR_INCOMPLETE))

    ; 數字（含小數點）
    If StringInStr("0123456789.", $c) > 0 Then
        Local $iStart = $g_iEvalPos
        Local $bDot = False
        While $g_iEvalPos <= StringLen($g_sEvalSrc)
            $c = StringMid($g_sEvalSrc, $g_iEvalPos, 1)
            If StringInStr("0123456789", $c) > 0 Then
                $g_iEvalPos += 1
            ElseIf $c = "." And Not $bDot Then
                $bDot = True
                $g_iEvalPos += 1
            Else
                ExitLoop
            EndIf
        WEnd
        Local $sNum = StringMid($g_sEvalSrc, $iStart, $g_iEvalPos - $iStart)
        If $sNum = "." Then Return _PErrArr(_L($S_ERR_DOT))
        Return _PArr(Number($sNum), False)
    EndIf

    ; 識別字：函數或常數
    If StringInStr("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", $c) > 0 Then
        Local $iStart2 = $g_iEvalPos
        While $g_iEvalPos <= StringLen($g_sEvalSrc)
            $c = StringMid($g_sEvalSrc, $g_iEvalPos, 1)
            If StringInStr("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", $c) > 0 Then
                $g_iEvalPos += 1
            Else
                ExitLoop
            EndIf
        WEnd
        Local $sName = StringLower(StringMid($g_sEvalSrc, $iStart2, $g_iEvalPos - $iStart2))
        Return _PName($sName)
    EndIf

    ; 括號
    If $c = "(" Then
        $g_iEvalPos += 1
        Local $a = _PExpr()
        If $g_bEvalErr Then Return $a
        If _PPeek() <> ")" Then Return _PErrArr(_L($S_ERR_BRACKET))
        $g_iEvalPos += 1
        Return $a
    EndIf

    Return _PErrArr(_L($S_ERR_CHAR))
EndFunc   ;==>_PPrimary

Func _PName($sName)
    If $sName = "pi" Then Return _PArr(3.141592653589793, False)
    If $sName = "e" Then Return _PArr(2.718281828459045, False)

    If _PPeek() <> "(" Then Return _PErrArr(_L($S_ERR_FUNCPAREN))
    $g_iEvalPos += 1

    Local $a1 = _PExpr()
    If $g_bEvalErr Then Return $a1
    If $a1[1] Then
        $a1[0] = $a1[0] / 100
        $a1[1] = False
    EndIf

    Local $a2 = $a1
    If $sName = "pow" Then
        If _PPeek() <> "," Then Return _PErrArr(_L($S_ERR_POWARG))
        $g_iEvalPos += 1
        $a2 = _PExpr()
        If $g_bEvalErr Then Return $a2
        If $a2[1] Then
            $a2[0] = $a2[0] / 100
            $a2[1] = False
        EndIf
    EndIf

    If _PPeek() <> ")" Then Return _PErrArr(_L($S_ERR_BRACKET))
    $g_iEvalPos += 1

    Return _PApply($sName, $a1[0], $a2[0])
EndFunc   ;==>_PName

Func _PApply($sName, $v1, $v2)
    Local $v
    Local $vPi = 3.141592653589793
    Local $vDegToRad = $vPi / 180

    Switch $sName
        Case "sin"
            If $g_bDegrees Then
                $v = Sin($v1 * $vDegToRad)
            Else
                $v = Sin($v1)
            EndIf
        Case "cos"
            If $g_bDegrees Then
                $v = Cos($v1 * $vDegToRad)
            Else
                $v = Cos($v1)
            EndIf
        Case "tan"
            If $g_bDegrees Then
                If Abs(Mod(Abs($v1), 180) - 90) < 1E-9 Then Return _PErrArr(_L($S_ERR_TAN))
                $v = Tan($v1 * $vDegToRad)
            Else
                $v = Tan($v1)
            EndIf
        Case "asin"
            If $v1 < -1 Or $v1 > 1 Then Return _PErrArr(_L($S_ERR_ASIN))
            If $g_bDegrees Then
                $v = ASin($v1) / $vDegToRad
            Else
                $v = ASin($v1)
            EndIf
        Case "acos"
            If $v1 < -1 Or $v1 > 1 Then Return _PErrArr(_L($S_ERR_ACOS))
            If $g_bDegrees Then
                $v = ACos($v1) / $vDegToRad
            Else
                $v = ACos($v1)
            EndIf
        Case "atan"
            If $g_bDegrees Then
                $v = ATan($v1) / $vDegToRad
            Else
                $v = ATan($v1)
            EndIf
        Case "sqrt"
            If $v1 < 0 Then Return _PErrArr(_L($S_ERR_SQRT))
            $v = Sqrt($v1)
        Case "abs"
            $v = Abs($v1)
        Case "ln"
            If $v1 <= 0 Then Return _PErrArr(_L($S_ERR_LN))
            $v = Log($v1)
        Case "log"
            If $v1 <= 0 Then Return _PErrArr(_L($S_ERR_LOG))
            $v = Log($v1) / Log(10)
        Case "exp"
            $v = Exp($v1)
        Case "fact"
            $v = _Factorial($v1)
            If $g_bEvalErr Then Return _PErrArr($g_sEvalErrMsg)
        Case "pow"
            $v = $v1 ^ $v2
            If @error Then Return _PErrArr(_L($S_ERR_POW))
        Case Else
            Return _PErrArr(_L($S_ERR_FUNC) & "「" & $sName & "」")
    EndSwitch

    If Abs($v) > 1E15 Then Return _PErrArr(_L($S_ERR_RANGE))
    Return _PArr($v, False)
EndFunc   ;==>_PApply

Func _Factorial($v)
    If $v < 0 Or $v <> Int($v) Then
        $g_bEvalErr = True
        $g_sEvalErrMsg = _L($S_ERR_FACTINT)
        Return 0
    EndIf
    If $v > 170 Then
        $g_bEvalErr = True
        $g_sEvalErrMsg = _L($S_ERR_FACTBIG)
        Return 0
    EndIf
    Local $i, $r = 1
    For $i = 2 To Int($v)
        $r = $r * $i
    Next
    Return $r
EndFunc   ;==>_Factorial
; ─────────────────────────────────────────────────────────────────────────────
;  九、答題測驗層
; ─────────────────────────────────────────────────────────────────────────────

Func _SetFeedback($sText, $iColorRGB)
    GUICtrlSetColor($lblFeedback, _BGR($iColorRGB))
    GUICtrlSetData($lblFeedback, $sText)
EndFunc   ;==>_SetFeedback

Func _QuizStart()
    Local $iCount = Int(Number(GUICtrlRead($cboQCount)))
    If $iCount <> 5 And $iCount <> 10 And $iCount <> 20 Then $iCount = 10
    If $iCount > $MAX_Q Then $iCount = $MAX_Q

    Local $i, $sShow, $sCalc, $vTruth, $iTry, $bOk
    For $i = 0 To $iCount - 1
        $bOk = False
        For $iTry = 1 To 40
            If _GenQuestion($sShow, $sCalc, $vTruth) Then
                $bOk = True
                ExitLoop
            EndIf
        Next
        If Not $bOk Then
            $sShow = "1 + 1"
            $sCalc = "1 + 1"
            $vTruth = 2
        EndIf
        $aQShow[$i] = $sShow
        $aQCalc[$i] = $sCalc
        $aQTruth[$i] = $vTruth
        $aQUser[$i] = ""
        $aQOk[$i] = False
        $aQAns[$i] = False
    Next

    $g_iQCount = $iCount
    $g_iQIdx = 0
    $g_iQRight = 0
    $g_bQuizOn = True

    GUICtrlSetData($btnQStart, _L($S_QUIZAGAIN))
    GUICtrlSetData($edtReport, "")
    _SetFeedback("", $C_MUTED)
    _ShowQuestion()
EndFunc   ;==>_QuizStart

; 產生一題：顯示字串、計算字串、正確答案
Func _GenQuestion(ByRef $sShow, ByRef $sCalc, ByRef $vTruth)
    Local $iKind = Random(1, 10, 1)
    Local $a, $b, $c, $q

    If $iKind <= 7 Then
        ; ── 四則運算 ──
        Local $iPattern = Random(1, 4, 1)
        Switch $iPattern
            Case 1
                $a = Random(2, 60, 1)
                $b = Random(2, 60, 1)
                If Random(0, 1, 1) = 0 Then
                    $sCalc = $a & " + " & $b
                    $sShow = $sCalc
                Else
                    $sCalc = $a & " - " & $b
                    $sShow = $sCalc
                EndIf
            Case 2
                ; 整除的除法
                $b = Random(2, 12, 1)
                $q = Random(2, 12, 1)
                $a = $b * $q
                $sCalc = $a & " / " & $b
                $sShow = $a & " ÷ " & $b
            Case 3
                $a = Random(2, 12, 1)
                $b = Random(2, 12, 1)
                $c = Random(2, 40, 1)
                If Random(0, 1, 1) = 0 Then
                    $sCalc = $a & " * " & $b & " - " & $c
                    $sShow = $a & " × " & $b & " − " & $c
                Else
                    $sCalc = $a & " * " & $b & " + " & $c
                    $sShow = $a & " × " & $b & " + " & $c
                EndIf
            Case Else
                ; 括號題
                $a = Random(2, 20, 1)
                $b = Random(2, 20, 1)
                $c = Random(2, 9, 1)
                $sCalc = "(" & $a & " + " & $b & ") * " & $c
                $sShow = "(" & $a & " + " & $b & ") × " & $c
        EndSwitch
    Else
        ; ── 函數題（一律以度數計，題面帶 ° 號避免歧義）──
        Local $iTpl = Random(1, 9, 1)
        Switch $iTpl
            Case 1
                $sCalc = "sin(30)"
                $sShow = "sin(30°)"
            Case 2
                $sCalc = "cos(60)"
                $sShow = "cos(60°)"
            Case 3
                $sCalc = "tan(45)"
                $sShow = "tan(45°)"
            Case 4
                $sCalc = "sin(90)"
                $sShow = "sin(90°)"
            Case 5
                $sCalc = "cos(0)"
                $sShow = "cos(0°)"
            Case 6
                $sCalc = "sqrt(49)"
                $sShow = "√49"
            Case 7
                $sCalc = "log(100)"
                $sShow = "log(100)"
            Case 8
                $sCalc = "fact(5)"
                $sShow = "5!"
            Case Else
                $sCalc = "pow(2, 8)"
                $sShow = "2^8"
        EndSwitch
    EndIf

    ; 以同一套求值引擎算出正確答案，避免題面與答案不同步
    Local $bSaved = $g_bDegrees
    $g_bDegrees = True
    Local $sErr, $v
    Local $bOk = _Calc($sCalc, $sErr, $v)
    $g_bDegrees = $bSaved
    If Not $bOk Then Return False

    $vTruth = $v
    Return True
EndFunc   ;==>_GenQuestion

Func _ShowQuestion()
    If $g_iQIdx >= $g_iQCount Then
        _QuizFinish()
        Return
    EndIf
    GUICtrlSetData($lblQuestion, $aQShow[$g_iQIdx] & "  =  ?")
    GUICtrlSetData($lblProgress, StringFormat(_L($S_QUIZPROG), $g_iQIdx + 1, $g_iQCount))
    GUICtrlSetData($inpAnswer, "")
    GUICtrlSetState($inpAnswer, $GUI_FOCUS)
EndFunc   ;==>_ShowQuestion

Func _QuizSubmit()
    If Not $g_bQuizOn Then
        _SetFeedback(_L($S_MSG_NOTSTART), $C_MUTED)
        Return
    EndIf

    Local $sAns = StringStripWS(GUICtrlRead($inpAnswer), 3)
    If $sAns = "" Then
        _SetFeedback(_L($S_MSG_NOANS), $C_MUTED)
        Return
    EndIf

    Local $sErr, $v, $bOk = False
    If _Calc($sAns, $sErr, $v) Then
        If Abs($v - $aQTruth[$g_iQIdx]) <= 1E-6 * _MaxNum(1, Abs($aQTruth[$g_iQIdx])) Then $bOk = True
    EndIf

    $aQUser[$g_iQIdx] = $sAns
    $aQOk[$g_iQIdx] = $bOk
    $aQAns[$g_iQIdx] = True

    If $bOk Then
        $g_iQRight += 1
        _SetFeedback(_L($S_FBRIGHT), $C_OK)
    Else
        _SetFeedback(StringReplace(_L($S_FBWRONG), "%s", _FmtNum($aQTruth[$g_iQIdx])), $C_ERR)
    EndIf

    $g_iQIdx += 1
    _ShowQuestion()
EndFunc   ;==>_QuizSubmit

Func _QuizFinish()
    $g_bQuizOn = False
    Local $iTotal = $g_iQCount
    Local $iRight = $g_iQRight
    Local $iWrong = $iTotal - $iRight
    Local $iRate = Int(Round(($iRight / $iTotal) * 100))
    Local $iScore = $iRate
    Local $sGrade
    If $iScore >= 90 Then
        $sGrade = _L($S_GA)
    ElseIf $iScore >= 75 Then
        $sGrade = _L($S_GB)
    ElseIf $iScore >= 60 Then
        $sGrade = _L($S_GC)
    Else
        $sGrade = _L($S_GD)
    EndIf

    Local $s = _L($S_QRESULT) & @CRLF
    $s &= _Repeat("-", 58) & @CRLF
    $s &= StringFormat(_L($S_QLINE1), $iTotal, $iRight, $iWrong) & @CRLF
    $s &= StringFormat(_L($S_QLINE2), $iRate, $iScore, $sGrade) & @CRLF
    $s &= @CRLF & _L($S_QLINE3) & @CRLF

    Local $i, $sMark, $sUser
    For $i = 0 To $iTotal - 1
        If Not $aQAns[$i] Then
            $sUser = _L($S_ANSNONE)
            $sMark = _L($S_ANSWRONG)
        ElseIf $aQOk[$i] Then
            $sUser = $aQUser[$i]
            $sMark = _L($S_ANSRIGHT)
        Else
            $sUser = $aQUser[$i]
            $sMark = _L($S_ANSWRONG) & "　" & _L($S_CORRECTANS) & _FmtNum($aQTruth[$i])
        EndIf
        $s &= StringFormat("%2d. ", $i + 1) & $aQShow[$i] & "　" & _L($S_YOURANS) & $sUser & "　" & $sMark & @CRLF
    Next

    GUICtrlSetData($edtReport, $s)
    GUICtrlSetData($lblQuestion, _L($S_QEND))
    GUICtrlSetData($lblProgress, StringFormat(_L($S_QUIZPROG), $iRight, $iTotal))
    GUICtrlSetData($btnQStart, _L($S_QUIZAGAIN))
EndFunc   ;==>_QuizFinish

Func _MaxNum($a, $b)
    If $a > $b Then Return $a
    Return $b
EndFunc   ;==>_MaxNum

; ─────────────────────────────────────────────────────────────────────────────
;  十、鍵盤輸入與共用工具
; ─────────────────────────────────────────────────────────────────────────────

Func _PollKeys()
    If $iView <> 4 Then Return
    Local $aFg = DllCall("user32.dll", "hwnd", "GetForegroundWindow")
    If @error Then Return
    If Number($aFg[0]) <> Number($hMain) Then
        Local $k
        For $k = 0 To UBound($aKeyDown) - 1
            $aKeyDown[$k] = False
        Next
        Return
    EndIf

    Local $i, $bNow, $sTok
    For $i = 0 To UBound($aKeyMap) - 1
        $bNow = _IsPressed($aKeyMap[$i][0])
        If $bNow And Not $aKeyDown[$i] Then
            $sTok = $aKeyMap[$i][1]
            _HandleKey($sTok)
        EndIf
        $aKeyDown[$i] = $bNow
    Next
EndFunc   ;==>_PollKeys

Func _HandleKey($sTok)
    If $bQuizView Then
        ; 答題頁只攔 Enter，其餘輸入交給輸入框處理
        If $sTok = "=" Then _QuizSubmit()
        Return
    EndIf

    If $sTok = "CLR" Then
        _HandleToken("C")
        Return
    EndIf
    If $sTok = "=" Then
        _DoEquals()
        Return
    EndIf
    If $sTok = "BS" Then
        _HandleToken("⌫")
        Return
    EndIf
    _HandleToken($sTok)
EndFunc   ;==>_HandleKey

; RGB → BGR（GUICtrlSetColor、GUISetBkColor 使用）
Func _BGR($iRGB)
    Local $iR = BitAND($iRGB, 0xFF)
    Local $iG = BitAND(BitShift($iRGB, 8), 0xFF)
    Local $iB = BitAND(BitShift($iRGB, 16), 0xFF)
    Return BitOR(BitShift($iB, -16), BitShift($iG, -8), $iR)
EndFunc   ;==>_BGR

; 數值顯示：整數原樣，小數最多 10 位並去除尾零
Func _FmtNum($v)
    If $v = 0 Then Return "0"
    Local $s = StringFormat("%.10f", $v)
    If StringInStr($s, ".") > 0 Then
        While StringRight($s, 1) = "0"
            $s = StringLeft($s, StringLen($s) - 1)
        WEnd
        If StringRight($s, 1) = "." Then $s = StringLeft($s, StringLen($s) - 1)
    EndIf
    If $s = "-0" Then $s = "0"
    If $s = "" Then $s = "0"
    Return $s
EndFunc   ;==>_FmtNum
; 字串重複（AutoIt 沒有內建 StringRepeat）
Func _Repeat($sCh, $iCount)
    Local $s = "", $i
    For $i = 1 To $iCount
        $s &= $sCh
    Next
    Return $s
EndFunc   ;==>_Repeat