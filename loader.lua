-- Полноценный лоадер словаря // heromyneam522-afk/Dictionary
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local BASE_URL = "https://raw.githubusercontent.com/heromyneam522-afk/Dictionary/main/"
local DB_URLS = {
	BASE_URL .. "words_db.lua",
	BASE_URL .. "words_db3.lua",
}

if CoreGui:FindFirstChild("GlassDictUI") then
	CoreGui.GlassDictUI:Destroy()
end

-- Загрузка и объединение частей словаря
local WordsDB = {}
local loadedParts = 0

for _, url in ipairs(DB_URLS) do
	local ok, part = pcall(function()
		return loadstring(game:HttpGet(url))()
	end)

	if ok and type(part) == "table" then
		loadedParts += 1
		for letter, list in pairs(part) do
			if type(list) == "table" then
				WordsDB[letter] = list
			end
		end
	else
		warn("[Словарь]: Не удалось загрузить часть -> " .. tostring(url))
	end
end

if loadedParts == 0 then
	WordsDB = {
		["А"] = {"Америка", "Афина", "Аквариум", "Арена", "Алтай", "Африка"},
		["Э"] = {"Эвакуация", "Эволюция", "Экзамен", "Экран", "Элемент", "Эмоция", "Энергия", "Этаж", "Этап", "Эхо"},
	}
	warn("[Словарь]: Включен резервный список слов.")
end

local Alphabet = {
	"А","Б","В","Г","Д","Е","Ё","Ж","З","И","Й",
	"К","Л","М","Н","О","П","Р","С","Т","У","Ф",
	"Х","Ц","Ч","Ш","Щ","Ъ","Ы","Ь","Э","Ю","Я"
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GlassDictUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

-- Кнопка открытия/закрытия
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 46, 0, 46)
ToggleBtn.Position = UDim2.new(0.05, 0, 0.2, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
ToggleBtn.BackgroundTransparency = 0.25
ToggleBtn.Text = "А-Я"
ToggleBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 15
ToggleBtn.Parent = ScreenGui

Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local ToggleStroke = Instance.new("UIStroke", ToggleBtn)
ToggleStroke.Color = Color3.fromRGB(255, 255, 255)
ToggleStroke.Transparency = 0.75
ToggleStroke.Thickness = 1.2

-- Главное окно (Glassmorphism)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 380)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
MainFrame.BackgroundTransparency = 0.22
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Transparency = 0.82
MainStroke.Thickness = 1.2

local GlassGradient = Instance.new("UIGradient", MainFrame)
GlassGradient.Rotation = 45
GlassGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 140, 150)),
})
GlassGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.85),
	NumberSequenceKeypoint.new(0.5, 0.95),
	NumberSequenceKeypoint.new(1, 0.90),
})

-- Шапка
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundTransparency = 1
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "СЛОВАРЬ // GLASS"
Title.TextColor3 = Color3.fromRGB(245, 245, 245)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundTransparency = 0.92
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
CloseBtn.Font = Enum.Font.GothamMedium
CloseBtn.TextSize = 18
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

-- Поле ввода буквы
local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(1, -24, 0, 34)
InputBox.Position = UDim2.new(0, 12, 0, 42)
InputBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
InputBox.BackgroundTransparency = 0.92
InputBox.PlaceholderText = "Введи букву (например: Э)..."
InputBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 160)
InputBox.Text = ""
InputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
InputBox.Font = Enum.Font.GothamMedium
InputBox.TextSize = 14
InputBox.ClearTextOnFocus = false
InputBox.Parent = MainFrame
Instance.new("UICorner", InputBox).CornerRadius = UDim.new(0, 10)

local InputStroke = Instance.new("UIStroke", InputBox)
InputStroke.Color = Color3.fromRGB(255, 255, 255)
InputStroke.Transparency = 0.85
InputStroke.Thickness = 1

-- Лента букв
local LettersScroll = Instance.new("ScrollingFrame")
LettersScroll.Size = UDim2.new(1, -24, 0, 36)
LettersScroll.Position = UDim2.new(0, 12, 0, 84)
LettersScroll.BackgroundTransparency = 1
LettersScroll.ScrollBarThickness = 2
LettersScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
LettersScroll.ScrollingDirection = Enum.ScrollingDirection.X
LettersScroll.CanvasSize = UDim2.new(0, #Alphabet * 34, 0, 0)
LettersScroll.Parent = MainFrame

local LettersLayout = Instance.new("UIListLayout", LettersScroll)
LettersLayout.FillDirection = Enum.FillDirection.Horizontal
LettersLayout.Padding = UDim.new(0, 4)

-- Список слов
local WordsScroll = Instance.new("ScrollingFrame")
WordsScroll.Size = UDim2.new(1, -24, 1, -134)
WordsScroll.Position = UDim2.new(0, 12, 0, 126)
WordsScroll.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
WordsScroll.BackgroundTransparency = 0.65
WordsScroll.ScrollBarThickness = 3
WordsScroll.ScrollBarImageColor3 = Color3.fromRGB(200, 200, 200)
WordsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
WordsScroll.Parent = MainFrame
Instance.new("UICorner", WordsScroll).CornerRadius = UDim.new(0, 10)

local WordsLayout = Instance.new("UIListLayout", WordsScroll)
WordsLayout.Padding = UDim.new(0, 4)

local WordsPadding = Instance.new("UIPadding", WordsScroll)
WordsPadding.PaddingTop = UDim.new(0, 6)
WordsPadding.PaddingLeft = UDim.new(0, 8)
WordsPadding.PaddingRight = UDim.new(0, 8)
WordsPadding.PaddingBottom = UDim.new(0, 6)

local function toUpperCyrillic(str)
	local lower = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
	local upper = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
	local res = string.upper(str)
	for i = 1, utf8.len(lower) do
		local l_char = string.sub(lower, utf8.offset(lower, i), utf8.offset(lower, i + 1) - 1)
		local u_char = string.sub(upper, utf8.offset(upper, i), utf8.offset(upper, i + 1) - 1)
		res = string.gsub(res, l_char, u_char)
	end
	return res
end

local function ShowWordsForLetter(rawInput)
	for _, child in ipairs(WordsScroll:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	if rawInput == "" then
		WordsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		return
	end

	local firstCharOffset = utf8.offset(rawInput, 2)
	local firstLetter = firstCharOffset and string.sub(rawInput, 1, firstCharOffset - 1) or rawInput
	local letter = toUpperCyrillic(firstLetter)

	local list = WordsDB[letter]
	if not list or #list == 0 then
		local emptyLbl = Instance.new("TextLabel")
		emptyLbl.Size = UDim2.new(1, 0, 0, 26)
		emptyLbl.BackgroundTransparency = 1
		emptyLbl.Text = "Нет слов на букву «" .. letter .. "»"
		emptyLbl.TextColor3 = Color3.fromRGB(160, 160, 170)
		emptyLbl.Font = Enum.Font.Gotham
		emptyLbl.TextSize = 13
		emptyLbl.TextXAlignment = Enum.TextXAlignment.Left
		emptyLbl.Parent = WordsScroll
		WordsScroll.CanvasSize = UDim2.new(0, 0, 0, 35)
		return
	end

	for index, word in ipairs(list) do
		local item = Instance.new("TextLabel")
		item.Size = UDim2.new(1, 0, 0, 24)
		item.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		item.BackgroundTransparency = 0.95
		item.Text = "  " .. index .. ". " .. word
		item.TextColor3 = Color3.fromRGB(235, 235, 240)
		item.Font = Enum.Font.Gotham
		item.TextSize = 13
		item.TextXAlignment = Enum.TextXAlignment.Left
		item.Parent = WordsScroll
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)
	end

	WordsScroll.CanvasSize = UDim2.new(0, 0, 0, #list * 28 + 12)
	WordsScroll.CanvasPosition = Vector2.new(0, 0)
end

for _, letter in ipairs(Alphabet) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 30, 0, 30)
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.BackgroundTransparency = 0.90
	btn.Text = letter
	btn.TextColor3 = Color3.fromRGB(240, 240, 240)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = LettersScroll
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	btn.MouseButton1Click:Connect(function()
		InputBox.Text = letter
		ShowWordsForLetter(letter)
	end)
end

InputBox:GetPropertyChangedSignal("Text"):Connect(function()
	ShowWordsForLetter(InputBox.Text)
end)

local function MakeDraggable(guiObject, dragHandle)
	local dragging, dragInput, dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiObject.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			guiObject.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

MakeDraggable(MainFrame, Header)
MakeDraggable(ToggleBtn, ToggleBtn)

local isOpen = true
local function ToggleMenu()
	isOpen = not isOpen
	if isOpen then
		MainFrame.Visible = true
		TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 320, 0, 380),
			BackgroundTransparency = 0.22,
		}):Play()
	else
		local tween = TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 320, 0, 0),
			BackgroundTransparency = 1,
		})
		tween:Play()
		tween.Completed:Connect(function()
			if not isOpen then
				MainFrame.Visible = false
			end
		end)
	end
end

ToggleBtn.MouseButton1Click:Connect(ToggleMenu)
CloseBtn.MouseButton1Click:Connect(ToggleMenu)
