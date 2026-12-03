-- Tycoon Investisseur v2 - Interface joueur
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local joueur = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("TycoonRemotes")
local RemoteNotification = remotes:WaitForChild("Notification")
local RemoteMAJArgent = remotes:WaitForChild("MAJArgent")
local RemoteVerifierCode = remotes:WaitForChild("VerifierCode")
local RemoteReincarner = remotes:WaitForChild("Reincarner")
local RemoteCollecterTout = remotes:WaitForChild("CollecterTout")
local RemoteClassement = remotes:WaitForChild("Classement")
local RemoteBanque = remotes:WaitForChild("Banque")
local RemoteFiscalite = remotes:WaitForChild("Fiscalite")
local RemoteEnchere = remotes:WaitForChild("Enchere")
local RemoteInfoMonde = remotes:WaitForChild("InfoMonde")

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

local function creerBouton(texte, position, couleur)
	local bouton = Instance.new("TextButton")
	bouton.Size = UDim2.new(0, 110, 0, 32)
	bouton.Position = position
	bouton.BackgroundColor3 = couleur or Color3.fromRGB(45, 110, 200)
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

-- Bandeau info-monde (jour, marche, inflation)
local bandeauMonde = Instance.new("Frame")
bandeauMonde.AnchorPoint = Vector2.new(0.5, 0)
bandeauMonde.Position = UDim2.new(0.5, 0, 0, 8)
bandeauMonde.Size = UDim2.new(0, 480, 0, 34)
bandeauMonde.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
bandeauMonde.BackgroundTransparency = 0.15
bandeauMonde.BorderSizePixel = 0
bandeauMonde.Parent = gui
arrondir(bandeauMonde, 10)

local labelMonde = Instance.new("TextLabel")
labelMonde.Size = UDim2.new(1, -20, 1, 0)
labelMonde.Position = UDim2.new(0, 10, 0, 0)
labelMonde.BackgroundTransparency = 1
labelMonde.TextColor3 = Color3.fromRGB(220, 225, 235)
labelMonde.TextSize = 15
labelMonde.Font = Enum.Font.GothamBold
labelMonde.Text = "Chargement du monde..."
labelMonde.Parent = bandeauMonde

-- Cadre argent (haut gauche)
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
labelTitre.Text = "TYCOON INVESTISSEUR v2"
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

-- Notifications (haut droite)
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

-- Les boutons restent utilisables meme si leaderstats tarde (correction v1.1.1)
task.spawn(function()
	local stats = joueur:WaitForChild("leaderstats", 60)
	if not stats then
		labelArgent.Text = "Reconnecte-toi"
		return
	end
	local valeurArgentStats = stats:WaitForChild("Argent", 30)
	if not valeurArgentStats then
		labelArgent.Text = "Reconnecte-toi"
		return
	end
	local function rafraichir()
		labelArgent.Text = formatMontant(valeurArgentStats.Value) .. " $"
	end
	valeurArgentStats:GetPropertyChangedSignal("Value"):Connect(rafraichir)
	rafraichir()
end)

-- Boutons (colonne gauche)
local boutonCodes = creerBouton("Codes", UDim2.new(0, 12, 1, -48))
local boutonAide = creerBouton("Aide", UDim2.new(0, 12, 1, -88))
local boutonClassement = creerBouton("Classement", UDim2.new(0, 12, 1, -128))
local boutonBanque = creerBouton("Banque", UDim2.new(0, 12, 1, -168), Color3.fromRGB(50, 140, 90))
local boutonImpots = creerBouton("Impots", UDim2.new(0, 12, 1, -208), Color3.fromRGB(170, 120, 40))
local boutonEncheres = creerBouton("Encheres", UDim2.new(0, 12, 1, -248), Color3.fromRGB(140, 60, 160))
-- Boutons (colonne droite)
local boutonCollecter = creerBouton("Collecter tout", UDim2.new(1, -122, 1, -88))
local boutonReincarner = creerBouton("Réincarner", UDim2.new(1, -122, 1, -48), Color3.fromRGB(170, 90, 220))

-- ============================================================ Panneau codes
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

-- ============================================================ Fabrique de panneaux
local function creerCadre(largeur, hauteur)
	local cadre = Instance.new("Frame")
	cadre.Size = UDim2.new(0, largeur, 0, hauteur)
	cadre.Position = UDim2.new(0.5, -largeur / 2, 0.5, -hauteur / 2)
	cadre.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
	cadre.BorderSizePixel = 0
	cadre.Visible = false
	cadre.Parent = gui
	arrondir(cadre, 12)

	local titre = Instance.new("TextLabel")
	titre.Size = UDim2.new(1, 0, 0, 34)
	titre.BackgroundTransparency = 1
	titre.TextColor3 = Color3.fromRGB(255, 215, 90)
	titre.TextSize = 18
	titre.Font = Enum.Font.GothamBold
	titre.Parent = cadre
	return cadre, titre
end

-- ============================================================ Panneau aide
local cadreAide, titreAide = creerCadre(400, 300)
titreAide.Text = "Comment jouer"

local texteAide = Instance.new("TextLabel")
texteAide.Size = UDim2.new(1, -36, 1, -80)
texteAide.Position = UDim2.new(0, 18, 0, 40)
texteAide.BackgroundTransparency = 1
texteAide.TextColor3 = Color3.fromRGB(220, 225, 235)
texteAide.TextSize = 13
texteAide.Font = Enum.Font.Gotham
texteAide.TextWrapped = true
texteAide.TextYAlignment = Enum.TextYAlignment.Top
texteAide.Text = table.concat({
	"1. E sur une parcelle : acheter (ou collecter le loyer).",
	"2. T : ameliorer (+50%/niveau, 5 max). Q : revendre (60%).",
	"3. F : co-propriete a deux (50/50 des loyers).",
	"4. Marche dynamique : les prix montent (Boom) et baissent (Crise).",
	"5. Banque : depot a 1%/min, credit avec remboursement auto,",
	"    assurance incendie (protege tes batiments).",
	"6. Impots : participe a la declaration fiscale (mini-jeu) pour des gains.",
	"7. Encheres : des parcelles sont mises aux encheres toutes les 5 min.",
	"8. Stade : x3 le Samedi. Hotels : revenus selon l'occupation.",
	"    Usines : polluent les voisins (-15%). Quartier historique :",
	"    non renovable mais tres rentable.",
	"9. Super-projet Aeroport : 5 phases a financer pour un revenu immense.",
	"10. Centre commercial : 4 boutiques louables individuellement.",
}, "\n")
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

-- ============================================================ Panneau classement
local cadreClassement, titreClassement = creerCadre(300, 360)
titreClassement.Text = "Top 10 des investisseurs"

local listeClassement = Instance.new("Frame")
listeClassement.Size = UDim2.new(1, -24, 1, -50)
listeClassement.Position = UDim2.new(0, 12, 0, 42)
listeClassement.BackgroundTransparency = 1
listeClassement.Parent = cadreClassement

local dispositionClassement = Instance.new("UIListLayout")
dispositionClassement.Padding = UDim.new(0, 4)
dispositionClassement.SortOrder = Enum.SortOrder.LayoutOrder
dispositionClassement.Parent = listeClassement

local fonctionRafraichirClassement
task.spawn(function()
	while true do
		task.wait(1)
		if cadreClassement.Visible and fonctionRafraichirClassement then
			fonctionRafraichirClassement()
		end
	end
end)

fonctionRafraichirClassement = function()
	local ok, liste = pcall(function()
		return RemoteClassement:InvokeServer()
	end)
	for _, enfant in ipairs(listeClassement:GetChildren()) do
		if enfant:IsA("TextLabel") then
			enfant:Destroy()
		end
	end
	if not ok or type(liste) ~= "table" or #liste == 0 then
		local vide = Instance.new("TextLabel")
		vide.Size = UDim2.new(1, 0, 0, 30)
		vide.BackgroundTransparency = 1
		vide.TextColor3 = Color3.fromRGB(180, 185, 200)
		vide.TextSize = 14
		vide.Font = Enum.Font.Gotham
		vide.Text = "Classement indisponible (active les API Services)."
		vide.Parent = listeClassement
		return
	end
	for _, entree in ipairs(liste) do
		local ligne = Instance.new("TextLabel")
		ligne.Size = UDim2.new(1, 0, 0, 26)
		ligne.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
		ligne.BackgroundTransparency = 0.3
		ligne.TextColor3 = entree.rang <= 3 and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(220, 225, 235)
		ligne.TextSize = 14
		ligne.Font = Enum.Font.GothamBold
		ligne.Text = " #" .. entree.rang .. "  " .. tostring(entree.nom) .. "  -  " .. formatMontant(entree.argent) .. " $"
		ligne.TextXAlignment = Enum.TextXAlignment.Left
		ligne.Parent = listeClassement
		arrondir(ligne, 6)
	end
end

-- ============================================================ Panneau banque
local cadreBanque, titreBanque = creerCadre(340, 330)
titreBanque.Text = "Banque & Finances"

local labelDepot = Instance.new("TextLabel")
labelDepot.Size = UDim2.new(1, -24, 0, 22)
labelDepot.Position = UDim2.new(0, 12, 0, 40)
labelDepot.BackgroundTransparency = 1
labelDepot.TextColor3 = Color3.fromRGB(120, 230, 130)
labelDepot.TextSize = 14
labelDepot.Font = Enum.Font.GothamBold
labelDepot.Text = "Depot : 0 $ (interets 1%/min)"
labelDepot.Parent = cadreBanque

local labelDette = Instance.new("TextLabel")
labelDette.Size = UDim2.new(1, -24, 0, 22)
labelDette.Position = UDim2.new(0, 12, 0, 64)
labelDette.BackgroundTransparency = 1
labelDette.TextColor3 = Color3.fromRGB(255, 130, 130)
labelDette.TextSize = 14
labelDette.Font = Enum.Font.GothamBold
labelDette.Text = "Credit : 0 $ (interets 2%/min, remb. auto)"
labelDette.Parent = cadreBanque

local labelAssurance = Instance.new("TextLabel")
labelAssurance.Size = UDim2.new(1, -24, 0, 22)
labelAssurance.Position = UDim2.new(0, 12, 0, 88)
labelAssurance.BackgroundTransparency = 1
labelAssurance.TextColor3 = Color3.fromRGB(150, 200, 255)
labelAssurance.TextSize = 14
labelAssurance.Font = Enum.Font.GothamBold
labelAssurance.Text = "Assurance : inactive (1% des revenus/min)"
labelAssurance.Parent = cadreBanque

local fonctionRafraichirBanque
local function creerBoutonBanque(texte, action, y, couleur)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -32, 0, 32)
	b.Position = UDim2.new(0, 16, 0, y)
	b.BackgroundColor3 = couleur
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 14
	b.Font = Enum.Font.GothamBold
	b.Text = texte
	b.BorderSizePixel = 0
	b.Parent = cadreBanque
	arrondir(b, 8)
	b.MouseButton1Click:Connect(function()
		local ok, resultat = pcall(function()
			return RemoteBanque:InvokeServer(action)
		end)
		if ok and resultat and fonctionRafraichirBanque then
			fonctionRafraichirBanque(resultat)
			afficherNotification(resultat.message or "Operation effectuee", resultat.ok ~= false)
		end
	end)
end

creerBoutonBanque("Deposer 50 % de mon argent", "deposer", 118, Color3.fromRGB(50, 140, 90))
creerBoutonBanque("Retirer tout le depot", "retirer", 158, Color3.fromRGB(90, 110, 150))
creerBoutonBanque("Emprunter 200 000 $", "emprunter", 198, Color3.fromRGB(190, 130, 50))
creerBoutonBanque("Rembourser 100 000 $", "rembourser", 238, Color3.fromRGB(170, 90, 90))
creerBoutonBanque("Activer / arreter l'assurance", "assurance", 278, Color3.fromRGB(70, 130, 180))

fonctionRafraichirBanque = function(donnees)
	if not donnees then
		local ok, resultat = pcall(function()
			return RemoteBanque:InvokeServer("etat")
		end)
		if not ok or not resultat then return end
		donnees = resultat
	end
	labelDepot.Text = "Depot : " .. formatMontant(donnees.depot or 0) .. " $ (interets 1%/min)"
	labelDette.Text = "Credit : " .. formatMontant(donnees.dette or 0) .. " $ (interets 2%/min, remb. auto)"
	if donnees.assurance then
		labelAssurance.Text = "Assurance : ACTIVEE (protege contre les incendies)"
		labelAssurance.TextColor3 = Color3.fromRGB(120, 230, 130)
	else
		labelAssurance.Text = "Assurance : inactive (1% des revenus/min)"
		labelAssurance.TextColor3 = Color3.fromRGB(150, 200, 255)
	end
end

-- ============================================================ Panneau fiscalite
local cadreFiscalite, titreFiscalite = creerCadre(380, 250)
titreFiscalite.Text = "Declaration fiscale"

local labelFiscalTimer = Instance.new("TextLabel")
labelFiscalTimer.Size = UDim2.new(1, -24, 0, 20)
labelFiscalTimer.Position = UDim2.new(0, 12, 0, 36)
labelFiscalTimer.BackgroundTransparency = 1
labelFiscalTimer.TextColor3 = Color3.fromRGB(255, 215, 90)
labelFiscalTimer.TextSize = 13
labelFiscalTimer.Font = Enum.Font.Gotham
labelFiscalTimer.Text = "Choisis la bonne declaration !"
labelFiscalTimer.Parent = cadreFiscalite

local boutonsFiscaux = {}
for i = 1, 3 do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -32, 0, 38)
	b.Position = UDim2.new(0, 16, 0, 62 + (i - 1) * 50)
	b.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
	b.TextColor3 = Color3.fromRGB(235, 240, 250)
	b.TextSize = 13
	b.Font = Enum.Font.Gotham
	b.Text = "Option " .. i
	b.BorderSizePixel = 0
	b.Parent = cadreFiscalite
	arrondir(b, 8)
	b.MouseButton1Click:Connect(function()
		local ok, resultat = pcall(function()
			return RemoteFiscalite:InvokeServer(i)
		end)
		if ok and resultat then
			labelFiscalTimer.Text = resultat.message or "Declaration envoyee !"
			labelFiscalTimer.TextColor3 = resultat.ok ~= false and Color3.fromRGB(120, 230, 130) or Color3.fromRGB(255, 130, 130)
			if resultat.ok ~= false then
				afficherNotification("Fiscalite : " .. (resultat.gain and ("+" .. formatMontant(resultat.gain) .. " $") or (resultat.message or "gains recus")), true)
			end
		end
	end)
	boutonsFiscaux[i] = b
end

-- ============================================================ Panneau encheres
local cadreEnchere, titreEnchere = creerCadre(340, 220)
titreEnchere.Text = "Enchere de parcelle"

local labelEnchere = Instance.new("TextLabel")
labelEnchere.Size = UDim2.new(1, -24, 0, 46)
labelEnchere.Position = UDim2.new(0, 12, 0, 38)
labelEnchere.BackgroundTransparency = 1
labelEnchere.TextColor3 = Color3.fromRGB(220, 225, 235)
labelEnchere.TextSize = 14
labelEnchere.Font = Enum.Font.Gotham
labelEnchere.TextWrapped = true
labelEnchere.TextYAlignment = Enum.TextYAlignment.Top
labelEnchere.Text = "Aucune enchere en cours pour le moment."
labelEnchere.Parent = cadreEnchere

local labelEnchereResultat = Instance.new("TextLabel")
labelEnchereResultat.Size = UDim2.new(1, -24, 0, 40)
labelEnchereResultat.Position = UDim2.new(0, 12, 0, 134)
labelEnchereResultat.BackgroundTransparency = 1
labelEnchereResultat.TextColor3 = Color3.fromRGB(220, 225, 235)
labelEnchereResultat.TextSize = 13
labelEnchereResultat.Font = Enum.Font.Gotham
labelEnchereResultat.TextWrapped = true
labelEnchereResultat.TextYAlignment = Enum.TextYAlignment.Top
labelEnchereResultat.Text = ""
labelEnchereResultat.Parent = cadreEnchere

local boutonSurencherir = Instance.new("TextButton")
boutonSurencherir.Size = UDim2.new(1, -32, 0, 34)
boutonSurencherir.Position = UDim2.new(0, 16, 0, 92)
boutonSurencherir.BackgroundColor3 = Color3.fromRGB(140, 60, 160)
boutonSurencherir.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonSurencherir.TextSize = 14
boutonSurencherir.Font = Enum.Font.GothamBold
boutonSurencherir.Text = "Surencherir (+10 %)"
boutonSurencherir.BorderSizePixel = 0
boutonSurencherir.Parent = cadreEnchere
arrondir(boutonSurencherir, 8)

boutonSurencherir.MouseButton1Click:Connect(function()
	local ok, resultat = pcall(function()
		return RemoteEnchere:InvokeServer()
	end)
	if ok and resultat and labelEnchereResultat then
		labelEnchereResultat.Text = resultat.message or ""
		labelEnchereResultat.TextColor3 = resultat.ok ~= false and Color3.fromRGB(120, 230, 130) or Color3.fromRGB(255, 130, 130)
	end
end)

-- ============================================================ Panneau reincarnation
local cadreReincarnation, titreReincarnation = creerCadre(320, 240)
titreReincarnation.Text = "Reincarnation"

local texteReincarnation = Instance.new("TextLabel")
texteReincarnation.Size = UDim2.new(1, -32, 0, 120)
texteReincarnation.Position = UDim2.new(0, 16, 0, 40)
texteReincarnation.BackgroundTransparency = 1
texteReincarnation.TextColor3 = Color3.fromRGB(220, 225, 235)
texteReincarnation.TextSize = 14
texteReincarnation.Font = Enum.Font.Gotham
texteReincarnation.TextWrapped = true
texteReincarnation.TextYAlignment = Enum.TextYAlignment.Top
texteReincarnation.Text = "Repart de zero et recois un bonus permanent :\n\n+25 % de revenus sur TOUS tes batiments, pour toujours (cumulable).\n\nAttention : tu perds ton argent, ton depot et tous tes batiments !"
texteReincarnation.Parent = cadreReincarnation

local boutonConfirmer = Instance.new("TextButton")
boutonConfirmer.Size = UDim2.new(1, -32, 0, 36)
boutonConfirmer.Position = UDim2.new(0, 16, 0, 168)
boutonConfirmer.BackgroundColor3 = Color3.fromRGB(170, 90, 220)
boutonConfirmer.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonConfirmer.TextSize = 15
boutonConfirmer.Font = Enum.Font.GothamBold
boutonConfirmer.Text = "Reincarner (1M $ requis)"
boutonConfirmer.BorderSizePixel = 0
boutonConfirmer.Parent = cadreReincarnation
arrondir(boutonConfirmer, 8)

local labelReincarnation = Instance.new("TextLabel")
labelReincarnation.Size = UDim2.new(1, -32, 0, 24)
labelReincarnation.Position = UDim2.new(0, 16, 0, 208)
labelReincarnation.BackgroundTransparency = 1
labelReincarnation.TextColor3 = Color3.fromRGB(255, 120, 120)
labelReincarnation.TextSize = 14
labelReincarnation.Font = Enum.Font.Gotham
labelReincarnation.Text = ""
labelReincarnation.Parent = cadreReincarnation

boutonConfirmer.MouseButton1Click:Connect(function()
	local ok, resultat = pcall(function()
		return RemoteReincarner:InvokeServer()
	end)
	if ok and resultat then
		labelReincarnation.Text = resultat.message or ""
		labelReincarnation.TextColor3 = resultat.ok and Color3.fromRGB(120, 230, 130) or Color3.fromRGB(255, 120, 120)
		if resultat.ok then
			afficherNotification(resultat.message, true)
		end
	end
end)

-- ============================================================ Navigation
local cadres = {cadreCodes, cadreAide, cadreClassement, cadreBanque, cadreFiscalite, cadreEnchere, cadreReincarnation}
local function basculer(cadre)
	for _, c in ipairs(cadres) do
		c.Visible = (c == cadre) and not cadre.Visible or false
	end
end

boutonCodes.MouseButton1Click:Connect(function()
	basculer(cadreCodes)
end)

boutonAide.MouseButton1Click:Connect(function()
	basculer(cadreAide)
end)

boutonFermer.MouseButton1Click:Connect(function()
	cadreAide.Visible = false
end)

boutonClassement.MouseButton1Click:Connect(function()
	local visible = not cadreClassement.Visible
	basculer(cadreClassement)
	cadreClassement.Visible = visible
	if visible then
		fonctionRafraichirClassement()
	end
end)

boutonBanque.MouseButton1Click:Connect(function()
	basculer(cadreBanque)
	if cadreBanque.Visible then
		fonctionRafraichirBanque()
	end
end)

boutonImpots.MouseButton1Click:Connect(function()
	basculer(cadreFiscalite)
end)

boutonEncheres.MouseButton1Click:Connect(function()
	basculer(cadreEnchere)
end)

boutonCollecter.MouseButton1Click:Connect(function()
	RemoteCollecterTout:FireServer()
end)

boutonReincarner.MouseButton1Click:Connect(function()
	basculer(cadreReincarnation)
end)

-- ============================================================ Bandeau infos du monde
local fiscaliteActive = false

RemoteInfoMonde.OnClientEvent:Connect(function(info)
	if not info then return end

	labelMonde.Text = string.format("%s | Marche : %s (x%.2f) | Inflation : +%d%%",
		tostring(info.jour or "Jour ?"),
		tostring(info.marcheEtat or "Stable"),
		info.marcheMult or 1,
		math.floor(((info.inflation or 1) - 1) * 100 + 0.5))

	if info.enchere and next(info.enchere) then
		local e = info.enchere
		labelEnchere.Text = string.format("Parcelle rare : %s\nPrix actuel : %s $ (%d s restantes)",
			tostring(e.nom or "Parcelle"),
			formatMontant(e.offre or e.prix or 0),
			e.reste or 0)
		if e.moi then
			labelEnchere.Text = labelEnchere.Text .. "\nTu es le meilleur encherisseur !"
		end
	elseif cadreEnchere.Visible then
		labelEnchere.Text = "Aucune enchere en cours pour le moment."
	end

	if info.fiscalite and next(info.fiscalite) then
		local f = info.fiscalite
		if f.repondu and f.repondu[joueur.UserId] then
			labelFiscalTimer.Text = "Tu as deja declare ! Attends la prochaine."
			labelFiscalTimer.TextColor3 = Color3.fromRGB(255, 215, 90)
			fiscaliteActive = false
			cadreFiscalite.Visible = false
		else
			labelFiscalTimer.Text = "Declaration ouverte : " .. (f.reste or 0) .. " s restantes"
			labelFiscalTimer.TextColor3 = Color3.fromRGB(255, 215, 90)
			if not fiscaliteActive then
				fiscaliteActive = true
				for i, b in ipairs(boutonsFiscaux) do
					b.Text = (f.options and f.options[i]) or ("Option " .. i)
				end
				if not cadreFiscalite.Visible and not cadreCodes.Visible and not cadreAide.Visible then
					cadreFiscalite.Visible = true
				end
			end
		end
	elseif fiscaliteActive then
		fiscaliteActive = false
		labelFiscalTimer.Text = "Choisis la bonne declaration !"
		cadreFiscalite.Visible = false
	end
end)
