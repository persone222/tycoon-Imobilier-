-- Tycoon Investisseur - Interface joueur
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local joueur = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("TycoonRemotes")
local RemoteNotification = remotes:WaitForChild("Notification")
local RemoteMAJArgent = remotes:WaitForChild("MAJArgent")
local RemoteVerifierCode = remotes:WaitForChild("VerifierCode")

local function formatMontant(n)
	n = math.floor(n + 0.5)
	if n >= 1e9 then
		return string.format("%.2fB", n / 1e9)
	end
	if n >= 1e6 then
		return string.format("%.2fM", n / 1e6)
	end
	if n >= 1e3 then
		return string.format("%.1fk", n / 1e3)
	end
	return tostring(n)
end

local gui = Instance.new("ScreenGui")
gui.Name = "TycoonInterface"
gui.ResetOnSpawn = false
gui.Parent = joueur:WaitForChild("PlayerGui")

local function arrondir(parent, rayon)
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, rayon)
	coin.Parent = parent
end

local function creerBouton(texte, position)
	local bouton = Instance.new("TextButton")
	bouton.Size = UDim2.new(0, 110, 0, 32)
	bouton.Position = position
	bouton.BackgroundColor3 = Color3.fromRGB(45, 110, 200)
	bouton.TextColor3 = Color3.fromRGB(255, 255, 255)
	bouton.TextSize = 15
	bouton.Font = Enum.Font.GothamBold
	bouton.Text = texte
	bouton.BorderSizePixel = 0
	bouton.AutoButtonColor = true
	bouton.Parent = gui
	arrondir(bouton, 8)
	return bouton
end

local cadreArgent = Instance.new("Frame")
cadreArgent.Size = UDim2.new(0, 250, 0, 84)
cadreArgent.Position = UDim2.new(0, 12, 0, 12)
cadreArgent.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
cadreArgent.BackgroundTransparency = 0.12
cadreArgent.BorderSizePixel = 0
cadreArgent.Parent = gui
arrondir(cadreArgent, 10)

local labelTitre = Instance.new("TextLabel")
labelTitre.Size = UDim2.new(1, -20, 0, 22)
labelTitre.Position = UDim2.new(0, 10, 0, 6)
labelTitre.BackgroundTransparency = 1
labelTitre.TextColor3 = Color3.fromRGB(255, 215, 90)
labelTitre.TextSize = 14
labelTitre.Font = Enum.Font.GothamBold
labelTitre.TextXAlignment = Enum.TextXAlignment.Left
labelTitre.Text = "TYCOON INVESTISSEUR"
labelTitre.Parent = cadreArgent

local labelArgent = Instance.new("TextLabel")
labelArgent.Size = UDim2.new(1, -20, 0, 30)
labelArgent.Position = UDim2.new(0, 10, 0, 26)
labelArgent.BackgroundTransparency = 1
labelArgent.TextColor3 = Color3.fromRGB(120, 230, 130)
labelArgent.TextSize = 24
labelArgent.Font = Enum.Font.GothamBold
labelArgent.TextXAlignment = Enum.TextXAlignment.Left
labelArgent.Text = "0 $"
labelArgent.Parent = cadreArgent

local labelRevenu = Instance.new("TextLabel")
labelRevenu.Size = UDim2.new(1, -20, 0, 20)
labelRevenu.Position = UDim2.new(0, 10, 0, 56)
labelRevenu.BackgroundTransparency = 1
labelRevenu.TextColor3 = Color3.fromRGB(200, 210, 230)
labelRevenu.TextSize = 14
labelRevenu.Font = Enum.Font.Gotham
labelRevenu.TextXAlignment = Enum.TextXAlignment.Left
labelRevenu.Text = "Revenu : 0 $/min"
labelRevenu.Parent = cadreArgent

local zoneNotifications = Instance.new("Frame")
zoneNotifications.Size = UDim2.new(0, 340, 0, 400)
zoneNotifications.Position = UDim2.new(1, -352, 0, 12)
zoneNotifications.BackgroundTransparency = 1
zoneNotifications.Parent = gui

local disposition = Instance.new("UIListLayout")
disposition.FillDirection = Enum.FillDirection.Vertical
disposition.HorizontalAlignment = Enum.HorizontalAlignment.Right
disposition.VerticalAlignment = Enum.VerticalAlignment.Top
disposition.Padding = UDim.new(0, 6)
disposition.SortOrder = Enum.SortOrder.LayoutOrder
disposition.Parent = zoneNotifications

local ordreNotification = 0
local function afficherNotification(texte, positif)
	ordreNotification = ordreNotification + 1
	local etiquette = Instance.new("TextLabel")
	etiquette.Size = UDim2.new(0, 340, 0, 40)
	etiquette.BackgroundColor3 = positif and Color3.fromRGB(35, 90, 45) or Color3.fromRGB(110, 45, 45)
	etiquette.BackgroundTransparency = 0.1
	etiquette.TextColor3 = Color3.fromRGB(255, 255, 255)
	etiquette.TextSize = 14
	etiquette.Font = Enum.Font.GothamBold
	etiquette.TextWrapped = true
	etiquette.Text = texte
	etiquette.BorderSizePixel = 0
	etiquette.LayoutOrder = ordreNotification
	etiquette.Parent = zoneNotifications
	arrondir(etiquette, 8)
	task.delay(4, function()
		local fondu = TweenService:Create(etiquette, TweenInfo.new(0.5), {TextTransparency = 1, BackgroundTransparency = 1})
		fondu:Play()
		fondu.Completed:Wait()
		etiquette:Destroy()
	end)
end

RemoteNotification.OnClientEvent:Connect(afficherNotification)

local function mettreAJourArgent(argent, revenuMinute)
	labelArgent.Text = formatMontant(argent) .. " $"
	labelRevenu.Text = "Revenu : " .. formatMontant(revenuMinute) .. " $/min"
end

RemoteMAJArgent.OnClientEvent:Connect(mettreAJourArgent)

local stats = joueur:WaitForChild("leaderstats")
local valeurArgentStats = stats:WaitForChild("Argent")
labelArgent.Text = formatMontant(valeurArgentStats.Value) .. " $"
valeurArgentStats:GetPropertyChangedSignal("Value"):Connect(function()
	labelArgent.Text = formatMontant(valeurArgentStats.Value) .. " $"
end)

local boutonCodes = creerBouton("Codes", UDim2.new(0, 12, 1, -88))
local boutonAide = creerBouton("Aide", UDim2.new(0, 12, 1, -48))

local cadreCodes = Instance.new("Frame")
cadreCodes.Size = UDim2.new(0, 320, 0, 170)
cadreCodes.Position = UDim2.new(0.5, -160, 0.5, -85)
cadreCodes.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
cadreCodes.BorderSizePixel = 0
cadreCodes.Visible = false
cadreCodes.Parent = gui
arrondir(cadreCodes, 12)

local titreCodes = Instance.new("TextLabel")
titreCodes.Size = UDim2.new(1, 0, 0, 36)
titreCodes.BackgroundTransparency = 1
titreCodes.TextColor3 = Color3.fromRGB(255, 215, 90)
titreCodes.TextSize = 18
titreCodes.Font = Enum.Font.GothamBold
titreCodes.Text = "Codes promo"
titreCodes.Parent = cadreCodes

local champCode = Instance.new("TextBox")
champCode.Size = UDim2.new(1, -40, 0, 36)
champCode.Position = UDim2.new(0, 20, 0, 44)
champCode.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
champCode.TextColor3 = Color3.fromRGB(255, 255, 255)
champCode.PlaceholderText = "Entre un code ici..."
champCode.PlaceholderColor3 = Color3.fromRGB(150, 150, 160)
champCode.Text = ""
champCode.TextSize = 16
champCode.Font = Enum.Font.Gotham
champCode.ClearTextOnFocus = false
champCode.BorderSizePixel = 0
champCode.Parent = cadreCodes
arrondir(champCode, 8)

local boutonValider = Instance.new("TextButton")
boutonValider.Size = UDim2.new(1, -40, 0, 36)
boutonValider.Position = UDim2.new(0, 20, 0, 90)
boutonValider.BackgroundColor3 = Color3.fromRGB(60, 160, 80)
boutonValider.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonValider.TextSize = 16
boutonValider.Font = Enum.Font.GothamBold
boutonValider.Text = "Valider"
boutonValider.BorderSizePixel = 0
boutonValider.Parent = cadreCodes
arrondir(boutonValider, 8)

local labelResultat = Instance.new("TextLabel")
labelResultat.Size = UDim2.new(1, -40, 0, 24)
labelResultat.Position = UDim2.new(0, 20, 0, 132)
labelResultat.BackgroundTransparency = 1
labelResultat.TextColor3 = Color3.fromRGB(255, 120, 120)
labelResultat.TextSize = 14
labelResultat.Font = Enum.Font.Gotham
labelResultat.Text = ""
labelResultat.Parent = cadreCodes

local function validerCode()
	local resultat = RemoteVerifierCode:InvokeServer(champCode.Text)
	labelResultat.Text = resultat.message
	labelResultat.TextColor3 = resultat.ok and Color3.fromRGB(120, 230, 130) or Color3.fromRGB(255, 120, 120)
	if resultat.ok then
		champCode.Text = ""
	end
end

boutonValider.MouseButton1Click:Connect(validerCode)

champCode.FocusLost:Connect(function(entree)
	if entree then
		validerCode()
	end
end)

local cadreAide = Instance.new("Frame")
cadreAide.Size = UDim2.new(0, 380, 0, 260)
cadreAide.Position = UDim2.new(0.5, -190, 0.5, -130)
cadreAide.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
cadreAide.BorderSizePixel = 0
cadreAide.Visible = false
cadreAide.Parent = gui
arrondir(cadreAide, 12)

local titreAide = Instance.new("TextLabel")
titreAide.Size = UDim2.new(1, 0, 0, 36)
titreAide.BackgroundTransparency = 1
titreAide.TextColor3 = Color3.fromRGB(255, 215, 90)
titreAide.TextSize = 18
titreAide.Font = Enum.Font.GothamBold
titreAide.Text = "Comment jouer"
titreAide.Parent = cadreAide

local texteAide = Instance.new("TextLabel")
texteAide.Size = UDim2.new(1, -36, 1, -80)
texteAide.Position = UDim2.new(0, 18, 0, 40)
texteAide.BackgroundTransparency = 1
texteAide.TextColor3 = Color3.fromRGB(220, 225, 235)
texteAide.TextSize = 14
texteAide.Font = Enum.Font.Gotham
texteAide.TextWrapped = true
texteAide.TextYAlignment = Enum.TextYAlignment.Top
texteAide.Text = "1. Approche-toi d'une parcelle libre et appuie sur E pour acheter le batiment.\n\n2. Les loyers s'accumulent tout seuls : appuie sur E pour les collecter (jusqu'a 10 minutes d'avance).\n\n3. Appuie sur T pour ameliorer un batiment : son loyer augmente de 50 % par niveau (5 niveaux max).\n\n4. Appuie sur Q pour revendre un batiment (tu recuperes 60 % de ton investissement).\n\n5. Reinvestis dans des batiments plus chers et deviens le plus gros investisseur de la ville !"
texteAide.Parent = cadreAide

local boutonFermer = Instance.new("TextButton")
boutonFermer.Size = UDim2.new(0, 110, 0, 30)
boutonFermer.Position = UDim2.new(0.5, -55, 1, -40)
boutonFermer.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
boutonFermer.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonFermer.TextSize = 14
boutonFermer.Font = Enum.Font.GothamBold
boutonFermer.Text = "Fermer"
boutonFermer.BorderSizePixel = 0
boutonFermer.Parent = cadreAide
arrondir(boutonFermer, 8)

boutonCodes.MouseButton1Click:Connect(function()
	cadreCodes.Visible = not cadreCodes.Visible
	cadreAide.Visible = false
end)

boutonAide.MouseButton1Click:Connect(function()
	cadreAide.Visible = not cadreAide.Visible
	cadreCodes.Visible = false
end)

boutonFermer.MouseButton1Click:Connect(function()
	cadreAide.Visible = false
end)
