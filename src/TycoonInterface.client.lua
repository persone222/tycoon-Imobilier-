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

	-- v3 : affiche l'evenement du monde en cours dans le bandeau
	local textesEvenements = {
		touristes = "VAGUE DE TOURISTES x3",
		effondrement = "EFFONDREMENT DU MARCHE",
	}
	local texteEvenement = ""
	if info.evenement and info.evenement ~= "" then
		texteEvenement = " | " .. (textesEvenements[info.evenement] or tostring(info.evenement))
			.. " (" .. (info.evenementFin or 0) .. "s)"
	end

	labelMonde.Text = string.format("%s | Marche : %s (x%.2f) | Inflation : +%d%%",
		tostring(info.jour or "Jour ?"),
		tostring(info.marcheEtat or "Stable"),
		info.marcheMult or 1,
		math.floor(((info.inflation or 1) - 1) * 100 + 0.5)) .. texteEvenement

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

-- ============================================================ v3 : progression, personnalisation, evenements
local RemoteProgression = remotes:WaitForChild("Progression")
local RemotePersonnaliser = remotes:WaitForChild("Personnaliser")
local RemoteEffet = remotes:WaitForChild("Effet")

local boutonPerso = creerBouton("Personnaliser", UDim2.new(0, 12, 1, -288), Color3.fromRGB(70, 130, 180))
local boutonProgression = creerBouton("Progression", UDim2.new(0, 12, 1, -328), Color3.fromRGB(200, 140, 50))

-- ============================================================ Panneau progression
local cadreProgression, titreProgression = creerCadre(430, 430)
titreProgression.Text = "Progression"

local labelNiveau = Instance.new("TextLabel")
labelNiveau.Size = UDim2.new(1, -24, 0, 40)
labelNiveau.Position = UDim2.new(0, 12, 0, 34)
labelNiveau.BackgroundTransparency = 1
labelNiveau.TextColor3 = Color3.fromRGB(255, 215, 90)
labelNiveau.TextSize = 14
labelNiveau.Font = Enum.Font.GothamBold
labelNiveau.TextWrapped = true
labelNiveau.TextYAlignment = Enum.TextYAlignment.Top
labelNiveau.Text = "Chargement..."
labelNiveau.Parent = cadreProgression

local labelQuete = Instance.new("TextLabel")
labelQuete.Size = UDim2.new(1, -24, 0, 30)
labelQuete.Position = UDim2.new(0, 12, 0, 76)
labelQuete.BackgroundTransparency = 1
labelQuete.TextColor3 = Color3.fromRGB(220, 225, 235)
labelQuete.TextSize = 13
labelQuete.Font = Enum.Font.Gotham
labelQuete.TextWrapped = true
labelQuete.Text = ""
labelQuete.Parent = cadreProgression

local boutonReclamer = Instance.new("TextButton")
boutonReclamer.Size = UDim2.new(0, 180, 0, 26)
boutonReclamer.Position = UDim2.new(0, 12, 0, 108)
boutonReclamer.BackgroundColor3 = Color3.fromRGB(50, 140, 90)
boutonReclamer.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonReclamer.TextSize = 13
boutonReclamer.Font = Enum.Font.GothamBold
boutonReclamer.Text = "Reclamer la quete"
boutonReclamer.BorderSizePixel = 0
boutonReclamer.Parent = cadreProgression
arrondir(boutonReclamer, 6)

local labelCompetences = Instance.new("TextLabel")
labelCompetences.Size = UDim2.new(1, -24, 0, 18)
labelCompetences.Position = UDim2.new(0, 12, 0, 140)
labelCompetences.BackgroundTransparency = 1
labelCompetences.TextColor3 = Color3.fromRGB(255, 215, 90)
labelCompetences.TextSize = 13
labelCompetences.Font = Enum.Font.GothamBold
labelCompetences.Text = "Arbre de competences"
labelCompetences.Parent = cadreProgression

local fonctionRafraichirProgression

local function creerBoutonAction(parent, texte, y, couleur, rappel)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.5, -18, 0, 26)
	b.Position = UDim2.new(0, 12, 0, y)
	b.BackgroundColor3 = couleur
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.Text = texte
	b.BorderSizePixel = 0
	b.Parent = parent
	arrondir(b, 6)
	b.MouseButton1Click:Connect(rappel)
	return b
end

local function demanderProgression(action, argument)
	local ok, resultat = pcall(function()
		return RemoteProgression:InvokeServer(action, argument)
	end)
	if ok and resultat then
		afficherNotification(resultat.message or "Effectue !", resultat.ok ~= false)
		if fonctionRafraichirProgression then
			fonctionRafraichirProgression()
		end
	end
end

local boutonsCompetences = {}
local nomsCompetences = {loyer = "Loyer +10%", revente = "Revente +10%", vitesse = "Vitesse +2"}
for i, cle in ipairs({"loyer", "revente", "vitesse"}) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1 / 3, -12, 0, 26)
	b.Position = UDim2.new((i - 1) / 3, 8, 0, 160)
	b.BackgroundColor3 = Color3.fromRGB(90, 110, 150)
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.Text = nomsCompetences[cle]
	b.BorderSizePixel = 0
	b.Parent = cadreProgression
	arrondir(b, 6)
	b.MouseButton1Click:Connect(function()
		demanderProgression("competence", cle)
	end)
	boutonsCompetences[cle] = b
end

local labelBoutique = Instance.new("TextLabel")
labelBoutique.Size = UDim2.new(1, -24, 0, 18)
labelBoutique.Position = UDim2.new(0, 12, 0, 192)
labelBoutique.BackgroundTransparency = 1
labelBoutique.TextColor3 = Color3.fromRGB(255, 215, 90)
labelBoutique.TextSize = 13
labelBoutique.Font = Enum.Font.GothamBold
labelBoutique.Text = "Boutique"
labelBoutique.Parent = cadreProgression

creerBoutonAction(cadreProgression, "Chien de garde 50k", 212, Color3.fromRGB(140, 95, 60), function()
	demanderProgression("pet", "chien")
end)
creerBoutonAction(cadreProgression, "Hibou comptable 200k", 212, Color3.fromRGB(150, 150, 170), function()
	demanderProgression("pet", "hibou")
end).Position = UDim2.new(0.5, 6, 0, 212)
creerBoutonAction(cadreProgression, "Velo 10k", 242, Color3.fromRGB(100, 140, 100), function()
	demanderProgression("monture", "velo")
end)
creerBoutonAction(cadreProgression, "Scooter 75k", 242, Color3.fromRGB(120, 100, 160), function()
	demanderProgression("monture", "scooter")
end).Position = UDim2.new(0.5, 6, 0, 242)
creerBoutonAction(cadreProgression, "Boost x2 loyer 10 min (20k)", 272, Color3.fromRGB(200, 140, 50), function()
	demanderProgression("boost")
end).Size = UDim2.new(1, -24, 0, 26)
creerBoutonAction(cadreProgression, "MYSTERY BOX 50k (batiment ou cash !)", 302, Color3.fromRGB(170, 60, 170), function()
	demanderProgression("mysterybox")
end).Size = UDim2.new(1, -24, 0, 26)

local labelTrophees = Instance.new("TextLabel")
labelTrophees.Size = UDim2.new(1, -24, 0, 18)
labelTrophees.Position = UDim2.new(0, 12, 0, 332)
labelTrophees.BackgroundTransparency = 1
labelTrophees.TextColor3 = Color3.fromRGB(255, 215, 90)
labelTrophees.TextSize = 13
labelTrophees.Font = Enum.Font.GothamBold
labelTrophees.Text = "Vitrine des trophees"
labelTrophees.Parent = cadreProgression

local vitrineTrophees = Instance.new("ScrollingFrame")
vitrineTrophees.Size = UDim2.new(1, -24, 0, 66)
vitrineTrophees.Position = UDim2.new(0, 12, 0, 352)
vitrineTrophees.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
vitrineTrophees.BorderSizePixel = 0
vitrineTrophees.ScrollBarThickness = 4
vitrineTrophees.CanvasSize = UDim2.new(0, 0, 0, 200)
vitrineTrophees.Parent = cadreProgression
arrondir(vitrineTrophees, 6)

local dispositionTrophees = Instance.new("UIListLayout")
dispositionTrophees.Padding = UDim.new(0, 2)
dispositionTrophees.SortOrder = Enum.SortOrder.LayoutOrder
dispositionTrophees.Parent = vitrineTrophees

local dernieresInfos = nil

fonctionRafraichirProgression = function()
	local ok, infos = pcall(function()
		return RemoteProgression:InvokeServer("info")
	end)
	if not ok or not infos or not infos.ok then
		return
	end
	dernieresInfos = infos
	labelNiveau.Text = string.format("Niveau %d  -  %d XP  -  %d point(s) de competence\nTitre : %s   |   Roulette : %d jour(s)   |   Streak collecte : x%d",
		infos.niveau, infos.xp, infos.points, tostring(infos.titre), infos.rouletteStreak, infos.streakCollecte)
	if infos.boostRestant > 0 then
		labelNiveau.Text = labelNiveau.Text .. "   |   BOOST x2 : " .. infos.boostRestant .. "s"
	end
	for cle, b in pairs(boutonsCompetences) do
		local niveauComp = (infos.competences and infos.competences[cle]) or 0
		b.Text = nomsCompetences[cle] .. " (" .. niveauComp .. ")"
	end
	if infos.quete then
		local etat = infos.quete.faite and " (reclamee !)" or (" (" .. (infos.quete.progression or 0) .. "/" .. infos.quete.objectif .. ")")
		labelQuete.Text = "Quete du jour : " .. tostring(infos.quete.texte) .. etat
	else
		labelQuete.Text = "Aucune quete pour le moment."
	end
	-- Vitrine des trophees
	for _, enfant in ipairs(vitrineTrophees:GetChildren()) do
		if enfant:IsA("TextLabel") then
			enfant:Destroy()
		end
	end
	local catalogue = {
		{cle = "premiersPas", nom = "Premiers pas"}, {cle = "portefeuille10", nom = "Grand portefeuille"},
		{cle = "millionnaire", nom = "Millionnaire"}, {cle = "multiMillionnaire", nom = "Multi-millionnaire"},
		{cle = "gratteCiel", nom = "Touche au ciel"}, {cle = "megapole", nom = "Empire urbain"},
		{cle = "perfectionniste", nom = "Perfectionniste"}, {cle = "nouveauDepart", nom = "Nouveau depart"},
		{cle = "amoureuxAnimaux", nom = "Amoureux des animaux"}, {cle = "stadeSamedi", nom = "Ambiance de match"},
	}
	for _, trophee in ipairs(catalogue) do
		local obtenu = infos.trophees and infos.trophees[trophee.cle]
		local ligne = Instance.new("TextLabel")
		ligne.Size = UDim2.new(1, -8, 0, 18)
		ligne.BackgroundTransparency = 1
		ligne.TextColor3 = obtenu and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(120, 125, 140)
		ligne.TextSize = 12
		ligne.Font = Enum.Font.Gotham
		ligne.Text = (obtenu and "[OK] " or "[ ] ") .. trophee.nom
		ligne.TextXAlignment = Enum.TextXAlignment.Left
		ligne.Parent = vitrineTrophees
	end
end

boutonReclamer.MouseButton1Click:Connect(function()
	demanderProgression("quete")
end)

-- ============================================================ Panneau personnalisation
local cadrePersonnaliser, titrePersonnaliser = creerCadre(430, 452)
titrePersonnaliser.Text = "Personnalisation"

local labelSelection = Instance.new("TextLabel")
labelSelection.Size = UDim2.new(1, -24, 0, 22)
labelSelection.Position = UDim2.new(0, 12, 0, 34)
labelSelection.BackgroundTransparency = 1
labelSelection.TextColor3 = Color3.fromRGB(120, 220, 255)
labelSelection.TextSize = 14
labelSelection.Font = Enum.Font.GothamBold
labelSelection.Text = "Aucun batiment : achete-en un d'abord !"
labelSelection.Parent = cadrePersonnaliser

local mesBatiments = {}
local selection = 1

local fonctionChargerListe

local function demanderPerso(action, argument)
	local batiment = mesBatiments[selection]
	local ok, resultat = pcall(function()
		return RemotePersonnaliser:InvokeServer(action, batiment and batiment.index, argument)
	end)
	if ok and resultat then
		afficherNotification(resultat.message or "Effectue !", resultat.ok ~= false)
		if fonctionChargerListe then
			fonctionChargerListe()
		end
	end
end

local boutonPrecedent = Instance.new("TextButton")
boutonPrecedent.Size = UDim2.new(0, 50, 0, 24)
boutonPrecedent.Position = UDim2.new(0, 12, 0, 58)
boutonPrecedent.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
boutonPrecedent.TextColor3 = Color3.fromRGB(235, 240, 250)
boutonPrecedent.TextSize = 14
boutonPrecedent.Font = Enum.Font.GothamBold
boutonPrecedent.Text = "<"
boutonPrecedent.BorderSizePixel = 0
boutonPrecedent.Parent = cadrePersonnaliser
arrondir(boutonPrecedent, 6)

local boutonSuivant = Instance.new("TextButton")
boutonSuivant.Size = UDim2.new(0, 50, 0, 24)
boutonSuivant.Position = UDim2.new(1, -62, 0, 58)
boutonSuivant.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
boutonSuivant.TextColor3 = Color3.fromRGB(235, 240, 250)
boutonSuivant.TextSize = 14
boutonSuivant.Font = Enum.Font.GothamBold
boutonSuivant.Text = ">"
boutonSuivant.BorderSizePixel = 0
boutonSuivant.BorderSizePixel = 0
boutonSuivant.Parent = cadrePersonnaliser
arrondir(boutonSuivant, 6)

local labelCouleur = Instance.new("TextLabel")
labelCouleur.Size = UDim2.new(1, -24, 0, 16)
labelCouleur.Position = UDim2.new(0, 12, 0, 86)
labelCouleur.BackgroundTransparency = 1
labelCouleur.TextColor3 = Color3.fromRGB(255, 215, 90)
labelCouleur.TextSize = 12
labelCouleur.Font = Enum.Font.GothamBold
labelCouleur.Text = "Couleur du batiment"
labelCouleur.Parent = cadrePersonnaliser

local couleursPredefinies = {220, 30, 60, 100, 150, 190, 260, 320}
for i, teinte in ipairs(couleursPredefinies) do
	local pastille = Instance.new("TextButton")
	pastille.Size = UDim2.new(1 / 8, -6, 0, 22)
	pastille.Position = UDim2.new((i - 1) / 8, 4, 0, 104)
	pastille.BackgroundColor3 = Color3.fromHSV(teinte / 255, 0.75, 0.95)
	pastille.Text = ""
	pastille.BorderSizePixel = 0
	pastille.Parent = cadrePersonnaliser
	arrondir(pastille, 4)
	pastille.MouseButton1Click:Connect(function()
		demanderPerso("couleur", teinte)
	end)
end

local labelSkin = Instance.new("TextLabel")
labelSkin.Size = UDim2.new(1, -24, 0, 16)
labelSkin.Position = UDim2.new(0, 12, 0, 132)
labelSkin.BackgroundTransparency = 1
labelSkin.TextColor3 = Color3.fromRGB(255, 215, 90)
labelSkin.TextSize = 12
labelSkin.Font = Enum.Font.GothamBold
labelSkin.Text = "Skins (20k) et amenagements"
labelSkin.Parent = cadrePersonnaliser

local boutonsSkin = {}
for i, nomSkin in ipairs({"Classique", "Moderne", "Futuriste"}) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1 / 3, -12, 0, 24)
	b.Position = UDim2.new((i - 1) / 3, 8, 0, 150)
	b.BackgroundColor3 = Color3.fromRGB(90, 110, 150)
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.Text = nomSkin
	b.BorderSizePixel = 0
	b.Parent = cadrePersonnaliser
	arrondir(b, 6)
	b.MouseButton1Click:Connect(function()
		demanderPerso("skin", i)
	end)
	table.insert(boutonsSkin, b)
end

local function creerBoutonPerso(texte, y, x, largeur, couleur, rappel)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, largeur, 0, 24)
	b.Position = UDim2.new(0, x, 0, y)
	b.BackgroundColor3 = couleur
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.Text = texte
	b.BorderSizePixel = 0
	b.Parent = cadrePersonnaliser
	arrondir(b, 6)
	b.MouseButton1Click:Connect(rappel)
	return b
end

creerBoutonPerso("Jardin 15k (+8%)", 178, 12, 196, Color3.fromRGB(80, 160, 80), function()
	demanderPerso("addon", "jardin")
end)
creerBoutonPerso("Piscine 30k (+15%)", 178, 220, 196, Color3.fromRGB(60, 150, 220), function()
	demanderPerso("addon", "piscine")
end)
creerBoutonPerso("Condo VIP 250k (+20%)", 206, 12, 196, Color3.fromRGB(170, 120, 220), function()
	demanderPerso("addon", "vip")
end)
creerBoutonPerso("Decoration saison 10k", 206, 220, 196, Color3.fromRGB(220, 120, 60), function()
	demanderPerso("addon", "deco")
end)

local champNom = Instance.new("TextBox")
champNom.Size = UDim2.new(1, -24, 0, 24)
champNom.Position = UDim2.new(0, 12, 0, 234)
champNom.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
champNom.TextColor3 = Color3.fromRGB(235, 240, 250)
champNom.PlaceholderText = "Nommer ce batiment (visible par tous)"
champNom.TextSize = 13
champNom.Font = Enum.Font.Gotham
champNom.ClearTextOnFocus = false
champNom.BorderSizePixel = 0
champNom.Parent = cadrePersonnaliser
arrondir(champNom, 6)

local boutonNom = Instance.new("TextButton")
boutonNom.Size = UDim2.new(1, -24, 0, 22)
boutonNom.Position = UDim2.new(0, 12, 0, 260)
boutonNom.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
boutonNom.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonNom.TextSize = 12
boutonNom.Font = Enum.Font.GothamBold
boutonNom.Text = "Valider le nom"
boutonNom.BorderSizePixel = 0
boutonNom.Parent = cadrePersonnaliser
arrondir(boutonNom, 6)
boutonNom.MouseButton1Click:Connect(function()
	demanderPerso("nom", champNom.Text)
end)

local champPub = Instance.new("TextBox")
champPub.Size = UDim2.new(1, -24, 0, 24)
champPub.Position = UDim2.new(0, 12, 0, 286)
champPub.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
champPub.TextColor3 = Color3.fromRGB(235, 240, 250)
champPub.PlaceholderText = "Panneau publicitaire (ex : VENTE DE PIZZA)"
champPub.TextSize = 13
champPub.Font = Enum.Font.Gotham
champPub.ClearTextOnFocus = false
champPub.BorderSizePixel = 0
champPub.Parent = cadrePersonnaliser
arrondir(champPub, 6)

local boutonPub = Instance.new("TextButton")
boutonPub.Size = UDim2.new(1, -24, 0, 22)
boutonPub.Position = UDim2.new(0, 12, 0, 312)
boutonPub.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
boutonPub.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonPub.TextSize = 12
boutonPub.Font = Enum.Font.GothamBold
boutonPub.Text = "Valider le panneau"
boutonPub.BorderSizePixel = 0
boutonPub.Parent = cadrePersonnaliser
arrondir(boutonPub, 6)
boutonPub.MouseButton1Click:Connect(function()
	demanderPerso("panneau", champPub.Text)
end)

local labelPerso = Instance.new("TextLabel")
labelPerso.Size = UDim2.new(1, -24, 0, 16)
labelPerso.Position = UDim2.new(0, 12, 0, 338)
labelPerso.BackgroundTransparency = 1
labelPerso.TextColor3 = Color3.fromRGB(255, 215, 90)
labelPerso.TextSize = 12
labelPerso.Font = Enum.Font.GothamBold
labelPerso.Text = "Ton look et tes vehicules"
labelPerso.Parent = cadrePersonnaliser

local function demanderPersoSansBatiment(action, argument)
	local ok, resultat = pcall(function()
		return RemotePersonnaliser:InvokeServer(action, nil, argument)
	end)
	if ok and resultat then
		afficherNotification(resultat.message or "Effectue !", resultat.ok ~= false)
	end
end

creerBoutonPerso("Tenue doree 100k", 356, 12, 128, Color3.fromRGB(190, 160, 60), function()
	demanderPersoSansBatiment("tenue", "doree")
end)
creerBoutonPerso("Emeraude 100k", 356, 146, 128, Color3.fromRGB(60, 180, 110), function()
	demanderPersoSansBatiment("tenue", "emeraude")
end)
creerBoutonPerso("Rubis 100k", 356, 280, 128, Color3.fromRGB(200, 70, 100), function()
	demanderPersoSansBatiment("tenue", "rubis")
end)
creerBoutonPerso("Sportive 30k", 384, 12, 128, Color3.fromRGB(180, 60, 60), function()
	demanderPersoSansBatiment("voiture", "sportive")
end)
creerBoutonPerso("Limousine 60k", 384, 146, 128, Color3.fromRGB(70, 70, 80), function()
	demanderPersoSansBatiment("voiture", "limousine")
end)
creerBoutonPerso("Electrique 45k", 384, 280, 128, Color3.fromRGB(60, 140, 220), function()
	demanderPersoSansBatiment("voiture", "electrique")
end)
creerBoutonPerso("Helicoptere 500k (vole avec G)", 412, 12, 404, Color3.fromRGB(70, 90, 140), function()
	demanderPersoSansBatiment("helico")
end)

fonctionChargerListe = function()
	local ok, resultat = pcall(function()
		return RemotePersonnaliser:InvokeServer("liste")
	end)
	if not ok or not resultat or not resultat.ok then
		return
	end
	mesBatiments = resultat.batiments or {}
	if #mesBatiments == 0 then
		labelSelection.Text = "Aucun batiment : achete-en un d'abord !"
		return
	end
	selection = math.clamp(selection, 1, #mesBatiments)
	local b = mesBatiments[selection]
	local extras = {}
	for cle in pairs(b.addons or {}) do
		table.insert(extras, cle)
	end
	labelSelection.Text = string.format("Batiment %d/%d : %s (niv. %d)%s",
		selection, #mesBatiments, tostring(b.nom), b.niveau or 1,
		#extras > 0 and ("  [" .. table.concat(extras, ", ") .. "]") or "")
end

boutonPrecedent.MouseButton1Click:Connect(function()
	if #mesBatiments > 0 then
		selection = selection == 1 and #mesBatiments or selection - 1
		fonctionChargerListe()
	end
end)

boutonSuivant.MouseButton1Click:Connect(function()
	if #mesBatiments > 0 then
		selection = selection == #mesBatiments and 1 or selection + 1
		fonctionChargerListe()
	end
end)

-- ============================================================ Navigation v3
table.insert(cadres, cadreProgression)
table.insert(cadres, cadrePersonnaliser)

boutonProgression.MouseButton1Click:Connect(function()
	basculer(cadreProgression)
	if cadreProgression.Visible then
		fonctionRafraichirProgression()
	end
end)

boutonPerso.MouseButton1Click:Connect(function()
	basculer(cadrePersonnaliser)
	if cadrePersonnaliser.Visible then
		selection = 1
		fonctionChargerListe()
	end
end)

task.spawn(function()
	while true do
		task.wait(3)
		if cadreProgression.Visible then
			fonctionRafraichirProgression()
		end
	end
end)

-- ============================================================ Effets visuels v3
local camera = workspace.CurrentCamera

RemoteEffet.OnClientEvent:Connect(function(typeEffet)
	if typeEffet == "confettis" or typeEffet == "feuartifice" then
		local perso = joueur.Character
		local racine = perso and perso:FindFirstChild("HumanoidRootPart")
		if not racine then
			return
		end
		for i = 1, 14 do
			local confetti = Instance.new("Part")
			confetti.Anchored = true
			confetti.CanCollide = false
			confetti.Size = Vector3.new(0.4, 0.4, 0.4)
			confetti.Color = Color3.fromHSV(math.random(), 0.85, 1)
			confetti.Material = typeEffet == "feuartifice" and Enum.Material.Neon or Enum.Material.SmoothPlastic
			confetti.CFrame = racine.CFrame * CFrame.new(math.random(-8, 8), typeEffet == "feuartifice" and -2 or 12, math.random(-8, 8))
			confetti.Parent = workspace
			local animation = TweenService:Create(confetti, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = confetti.Position + Vector3.new(math.random(-10, 10), typeEffet == "feuartifice" and math.random(15, 30) or math.random(-6, -14), math.random(-10, 10)),
				Transparency = 1,
			})
			animation:Play()
			game:GetService("Debris"):AddItem(confetti, 1.5)
		end
	elseif typeEffet == "seisme" then
		task.spawn(function()
			local humain = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
			for i = 1, 16 do
				camera.CFrame = camera.CFrame * CFrame.new(math.random(-12, 12) / 10, math.random(-12, 12) / 10, 0)
				task.wait(0.05)
			end
		end)
	end
end)

-- ============================================================ Vol en helicoptere (touche G)
task.spawn(function()
	local UserInputService = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local enVol = false

	local function attacherVol()
		if enVol then
			return
		end
		enVol = true
		task.spawn(function()
			local perso = joueur.Character
			local racine = perso and perso:FindFirstChild("HumanoidRootPart")
			local humain = perso and perso:FindFirstChildOfClass("Humanoid")
			if not racine or not humain then
				enVol = false
				return
			end
			humain.PlatformStand = false
			local corpsGyro = Instance.new("BodyGyro")
			corpsGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
			corpsGyro.D = 100
			corpsGyro.CFrame = racine.CFrame
			corpsGyro.Parent = racine
			local corpsVol = Instance.new("BodyVelocity")
			corpsVol.MaxForce = Vector3.new(400000, 400000, 400000)
			corpsVol.Velocity = Vector3.new(0, 0, 0)
			corpsVol.Parent = racine
			while enVol and joueur.Character and racine.Parent do
				local direction = Vector3.new(0, 0, 0)
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then
					direction = direction + camera.CFrame.LookVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then
					direction = direction - camera.CFrame.LookVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then
					direction = direction - camera.CFrame.RightVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then
					direction = direction + camera.CFrame.RightVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
					direction = direction + Vector3.new(0, 1, 0)
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
					direction = direction - Vector3.new(0, 1, 0)
				end
				corpsVol.Velocity = direction * 55
				corpsGyro.CFrame = CFrame.new(racine.Position, racine.Position + camera.CFrame.LookVector)
				RunService.RenderStepped:Wait()
			end
			corpsGyro:Destroy()
			corpsVol:Destroy()
		end)
	end

	UserInputService.InputBegan:Connect(function(entree, traite)
		if traite then
			return
		end
		if entree.KeyCode == Enum.KeyCode.G then
			if not joueur:GetAttribute("PeutVoler") then
				afficherNotification("Achete l'helicoptere (500k, panneau Personnaliser) pour voler !", false)
				return
			end
			if enVol then
				enVol = false
				afficherNotification("Helicoptere : vol arrete.", false)
			else
				afficherNotification("Helicoptere : ZQSD/WASD + Espace pour monter, Maj pour descendre.", true)
				attacherVol()
			end
		end
	end)
end)

-- ============================================================ v4 : interface (features 70 a 80)
local UserInputServiceV4 = game:GetService("UserInputService")
local RunServiceV4 = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local cameraV4 = workspace.CurrentCamera

-- ---------- Boutons v4
local boutonStats = creerBouton("Stats", UDim2.new(0, 12, 1, -368), Color3.fromRGB(60, 160, 190))
local boutonCarte = creerBouton("Carte (M)", UDim2.new(1, -122, 1, -128), Color3.fromRGB(110, 130, 80))
local boutonLangue = creerBouton("Langue : FR", UDim2.new(1, -122, 1, -168), Color3.fromRGB(90, 90, 140))
local boutonPerf = creerBouton("Graphismes", UDim2.new(1, -122, 1, -208), Color3.fromRGB(120, 90, 60))
local boutonJoueurs = creerBouton("Masquer joueurs", UDim2.new(1, -122, 1, -248), Color3.fromRGB(130, 70, 70))

-- ---------- Traduction FR / EN / ES (feature 77)
local LANGUES = {"FR", "EN", "ES"}
local langueIndex = 1
local TRADUCTIONS = {
	FR = {codes = "Codes", aide = "Aide", classement = "Classement", banque = "Banque", impots = "Impots", encheres = "Encheres", perso = "Personnaliser", progression = "Progression", stats = "Stats", reincarner = "Réincarner", collecter = "Collecter tout", carte = "Carte (M)", langue = "Langue : FR", perf = "Graphismes", joueurs = "Masquer joueurs"},
	EN = {codes = "Codes", aide = "Help", classement = "Leaderboard", banque = "Bank", impots = "Taxes", encheres = "Auctions", perso = "Customize", progression = "Progress", stats = "Stats", reincarner = "Rebirth", collecter = "Collect all", carte = "Map (M)", langue = "Language: EN", perf = "Graphics", joueurs = "Hide players"},
	ES = {codes = "Codigos", aide = "Ayuda", classement = "Clasificacion", banque = "Banco", impots = "Impuestos", encheres = "Subastas", perso = "Personalizar", progression = "Progreso", stats = "Datos", reincarner = "Renacer", collecter = "Cobrar todo", carte = "Mapa (M)", langue = "Idioma: ES", perf = "Graficos", joueurs = "Ocultar jugadores"},
}
local function appliquerLangue()
	local t = TRADUCTIONS[LANGUES[langueIndex]] or TRADUCTIONS.FR
	boutonCodes.Text = t.codes
	boutonAide.Text = t.aide
	boutonClassement.Text = t.classement
	boutonBanque.Text = t.banque
	boutonImpots.Text = t.impots
	boutonEncheres.Text = t.encheres
	boutonPerso.Text = t.perso
	boutonProgression.Text = t.progression
	boutonStats.Text = t.stats
	boutonReincarner.Text = t.reincarner
	boutonCollecter.Text = t.collecter
	boutonCarte.Text = t.carte
	boutonLangue.Text = t.langue
	boutonPerf.Text = t.perf
	boutonJoueurs.Text = t.joueurs
end

-- ---------- Donnees du monde recues en v4 (loyers prets, meteo, proprietes)
local infoMondeV4 = {pretes = {}, proprietes = {}, meteo = "clair"}
local flechesLoyers = {} -- [indexParcelle] = part avec fleche

-- son de loyer pret (feature 76)
local sonLoyer = Instance.new("Sound")
sonLoyer.SoundId = "rbxasset://sounds/electronicpingshort.wav"
sonLoyer.Volume = 0.5
sonLoyer.Parent = SoundService

local function supprimerFleche(index)
	local fleche = flechesLoyers[index]
	if fleche then
		fleche:Destroy()
		flechesLoyers[index] = nil
	end
end

RemoteInfoMonde.OnClientEvent:Connect(function(info)
	if not info then
		return
	end
	infoMondeV4.pretes = info.pretes or {}
	infoMondeV4.proprietes = info.proprietes or {}
	infoMondeV4.meteo = info.meteo or "clair"

	-- fleches au-dessus des loyers prets (feature 72) + son (feature 76)
	local vues = {}
	local nouvelleFleche = false
	for _, prete in ipairs(infoMondeV4.pretes) do
		vues[prete.i] = true
		if not flechesLoyers[prete.i] then
			local marqueur = Instance.new("Part")
			marqueur.Anchored = true
			marqueur.CanCollide = false
			marqueur.Transparency = 1
			marqueur.Size = Vector3.new(1, 1, 1)
			marqueur.CFrame = CFrame.new(prete.x, 16, prete.z)
			marqueur.Parent = workspace
			local panneau = Instance.new("BillboardGui")
			panneau.Size = UDim2.new(0, 120, 0, 34)
			panneau.AlwaysOnTop = true
			panneau.Adornee = marqueur
			panneau.Parent = marqueur
			local etiquette = Instance.new("TextLabel")
			etiquette.Size = UDim2.new(1, 0, 1, 0)
			etiquette.BackgroundTransparency = 0.2
			etiquette.BackgroundColor3 = Color3.fromRGB(40, 160, 80)
			etiquette.TextColor3 = Color3.fromRGB(255, 255, 255)
			etiquette.TextSize = 14
			etiquette.Font = Enum.Font.GothamBold
			etiquette.Text = "LOYER PRET !"
			etiquette.Parent = panneau
			flechesLoyers[prete.i] = marqueur
			nouvelleFleche = true
		end
	end
	for index in pairs(flechesLoyers) do
		if not vues[index] then
			supprimerFleche(index)
		end
	end
	if nouvelleFleche then
		sonLoyer:Play()
	end
end)

-- ---------- Mini-carte (feature 70)
local cadreCarte, titreCarte = creerCadre(300, 330)
titreCarte.Text = "Mini-carte de la ville"
table.insert(cadres, cadreCarte)

local fondCarte = Instance.new("Frame")
fondCarte.Size = UDim2.new(1, -30, 0, 240)
fondCarte.Position = UDim2.new(0, 15, 0, 40)
fondCarte.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
fondCarte.BorderSizePixel = 0
fondCarte.Parent = cadreCarte
arrondir(fondCarte, 8)

-- bornes du monde : x dans [-260, 330], z dans [-160, 310]
local carteMinX, carteMaxX = -320, 400
local carteMinZ, carteMaxZ = -420, 330
local function versCarte(x, z)
	local u = (x - carteMinX) / (carteMaxX - carteMinX)
	local v = (z - carteMinZ) / (carteMaxZ - carteMinZ)
	return UDim2.new(u, 0, v, 0)
end

local pointsProprietes = {}
local function dessinerPoint(position, taille, couleur)
	local point = Instance.new("Frame")
	point.Size = UDim2.new(0, taille, 0, taille)
	point.Position = position
	point.BackgroundColor3 = couleur
	point.BorderSizePixel = 0
	point.AnchorPoint = Vector2.new(0.5, 0.5)
	point.Parent = fondCarte
	arrondir(point, taille / 2)
	return point
end

-- points statiques : 24 parcelles de base + zones v4
local POS_PARCELLES = {}
for ligne = 1, 4 do
	for colonne = 1, 6 do
		table.insert(POS_PARCELLES, Vector3.new((colonne - 3.5) * 42, 0, (ligne - 2.5) * 54))
	end
end
table.insert(POS_PARCELLES, Vector3.new(-40, 0, 228))
table.insert(POS_PARCELLES, Vector3.new(40, 0, 228))
table.insert(POS_PARCELLES, Vector3.new(-40, 0, 272))
table.insert(POS_PARCELLES, Vector3.new(40, 0, 272))
table.insert(POS_PARCELLES, Vector3.new(230, 130, -30))
table.insert(POS_PARCELLES, Vector3.new(290, 130, -30))
table.insert(POS_PARCELLES, Vector3.new(230, 130, 30))
table.insert(POS_PARCELLES, Vector3.new(290, 130, 30))
table.insert(POS_PARCELLES, Vector3.new(-210, 0, -40))
table.insert(POS_PARCELLES, Vector3.new(-210, 0, 0))
table.insert(POS_PARCELLES, Vector3.new(-210, 0, 40))
table.insert(POS_PARCELLES, Vector3.new(-40, 0, -122))
table.insert(POS_PARCELLES, Vector3.new(40, 0, -122))
for _, pos in ipairs(POS_PARCELLES) do
	dessinerPoint(versCarte(pos.X, pos.Z), 7, Color3.fromRGB(90, 95, 110))
end

local etiquetteMeteoCarte = Instance.new("TextLabel")
etiquetteMeteoCarte.Size = UDim2.new(1, -30, 0, 26)
etiquetteMeteoCarte.Position = UDim2.new(0, 15, 1, -36)
etiquetteMeteoCarte.BackgroundTransparency = 1
etiquetteMeteoCarte.TextColor3 = Color3.fromRGB(200, 210, 230)
etiquetteMeteoCarte.TextSize = 13
etiquetteMeteoCarte.Font = Enum.Font.Gotham
etiquetteMeteoCarte.Text = "Meteo : clair"
etiquetteMeteoCarte.Parent = cadreCarte

local pionJoueur = dessinerPoint(versCarte(0, 125), 8, Color3.fromRGB(255, 255, 255))

task.spawn(function()
	while true do
		task.wait(0.5)
		-- mes proprietes en or, loyers prets en vert
		for _, point in ipairs(pointsProprietes) do
			point:Destroy()
		end
		pointsProprietes = {}
		for _, prop in ipairs(infoMondeV4.proprietes) do
			table.insert(pointsProprietes, dessinerPoint(versCarte(prop.x, prop.z), 8, Color3.fromRGB(255, 200, 60)))
		end
		for _, prete in ipairs(infoMondeV4.pretes) do
			table.insert(pointsProprietes, dessinerPoint(versCarte(prete.x, prete.z), 5, Color3.fromRGB(70, 230, 110)))
		end
		local perso = joueur.Character
		local racine = perso and perso:FindFirstChild("HumanoidRootPart")
		if racine then
			pionJoueur.Position = versCarte(racine.Position.X, racine.Position.Z)
		end
		local textesMeteo = {clair = "Meteo : clair", pluie = "Meteo : pluie", orage = "Meteo : ORAGE", neige = "Meteo : neige"}
		etiquetteMeteoCarte.Text = textesMeteo[infoMondeV4.meteo] or "Meteo : clair"
	end
end)

local function basculerCarte()
	basculer(cadreCarte)
end

-- ---------- Statistiques, graphique, journal, ROI, reventes (features 73, 74, 75, 80)
local cadreStats, titreStats = creerCadre(480, 440)
titreStats.Text = "Statistiques & journal"
table.insert(cadres, cadreStats)

local labelStatsGlobal = Instance.new("TextLabel")
labelStatsGlobal.Size = UDim2.new(1, -30, 0, 40)
labelStatsGlobal.Position = UDim2.new(0, 15, 0, 36)
labelStatsGlobal.BackgroundTransparency = 1
labelStatsGlobal.TextColor3 = Color3.fromRGB(220, 225, 235)
labelStatsGlobal.TextSize = 14
labelStatsGlobal.Font = Enum.Font.Gotham
labelStatsGlobal.TextXAlignment = Enum.TextXAlignment.Left
labelStatsGlobal.Text = "Chargement..."
labelStatsGlobal.Parent = cadreStats

-- graphique de richesse
local cadreGraphique = Instance.new("Frame")
cadreGraphique.Size = UDim2.new(1, -30, 0, 70)
cadreGraphique.Position = UDim2.new(0, 15, 0, 80)
cadreGraphique.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
cadreGraphique.BorderSizePixel = 0
cadreGraphique.Parent = cadreStats
arrondir(cadreGraphique, 6)

local titreGraphique = Instance.new("TextLabel")
titreGraphique.Size = UDim2.new(1, 0, 0, 14)
titreGraphique.BackgroundTransparency = 1
titreGraphique.TextColor3 = Color3.fromRGB(150, 160, 180)
titreGraphique.TextSize = 11
titreGraphique.Font = Enum.Font.GothamBold
titreGraphique.Text = "Richesse (30 dernieres mesures, 1 toutes les 30 s)"
titreGraphique.Parent = cadreGraphique

-- calculatrice de ROI (feature 75)
local champPrixROI = Instance.new("TextBox")
champPrixROI.Size = UDim2.new(0, 130, 0, 26)
champPrixROI.Position = UDim2.new(0, 15, 0, 160)
champPrixROI.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
champPrixROI.TextColor3 = Color3.fromRGB(230, 235, 245)
champPrixROI.PlaceholderText = "Prix ($)"
champPrixROI.Text = ""
champPrixROI.TextSize = 14
champPrixROI.Font = Enum.Font.Gotham
champPrixROI.Parent = cadreStats
arrondir(champPrixROI, 6)

local champRevenuROI = Instance.new("TextBox")
champRevenuROI.Size = UDim2.new(0, 130, 0, 26)
champRevenuROI.Position = UDim2.new(0, 155, 0, 160)
champRevenuROI.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
champRevenuROI.TextColor3 = Color3.fromRGB(230, 235, 245)
champRevenuROI.PlaceholderText = "Revenu/min ($)"
champRevenuROI.Text = ""
champRevenuROI.TextSize = 14
champRevenuROI.Font = Enum.Font.Gotham
champRevenuROI.Parent = cadreStats
arrondir(champRevenuROI, 6)

local labelROI = Instance.new("TextLabel")
labelROI.Size = UDim2.new(1, -300, 0, 26)
labelROI.Position = UDim2.new(0, 295, 0, 160)
labelROI.BackgroundTransparency = 1
labelROI.TextColor3 = Color3.fromRGB(255, 215, 90)
labelROI.TextSize = 13
labelROI.Font = Enum.Font.GothamBold
labelROI.TextXAlignment = Enum.TextXAlignment.Left
labelROI.Text = ""
labelROI.Parent = cadreStats

local boutonROI = creerBouton("Calculer ROI", UDim2.new(0, 15, 0, 192), Color3.fromRGB(60, 160, 190))
boutonROI.Parent = cadreStats
boutonROI.MouseButton1Click:Connect(function()
	local prix = tonumber(champPrixROI.Text)
	local revenu = tonumber(champRevenuROI.Text)
	if not prix or not revenu or prix <= 0 or revenu <= 0 then
		labelROI.Text = "Entre un prix et un revenu valides !"
		return
	end
	local remboursement = prix / revenu -- minutes
	local roiHeure = (revenu * 60 / prix) * 100
	labelROI.Text = string.format("Rembourse en %.0f min | ROI : %.0f %%/h", remboursement, roiHeure)
end)

-- journal d'activite (feature 74)
local titreJournal = Instance.new("TextLabel")
titreJournal.Size = UDim2.new(1, -30, 0, 18)
titreJournal.Position = UDim2.new(0, 15, 0, 232)
titreJournal.BackgroundTransparency = 1
titreJournal.TextColor3 = Color3.fromRGB(255, 215, 90)
titreJournal.TextSize = 13
titreJournal.Font = Enum.Font.GothamBold
titreJournal.TextXAlignment = Enum.TextXAlignment.Left
titreJournal.Text = "Journal d'activite"
titreJournal.Parent = cadreStats

local listeJournal = Instance.new("ScrollingFrame")
listeJournal.Size = UDim2.new(0.5, -22, 0, 140)
listeJournal.Position = UDim2.new(0, 15, 0, 252)
listeJournal.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
listeJournal.BorderSizePixel = 0
listeJournal.ScrollBarThickness = 4
listeJournal.CanvasSize = UDim2.new(0, 0, 0, 0)
listeJournal.Parent = cadreStats
arrondir(listeJournal, 6)

-- historique de revente (feature 80)
local titreVentes = Instance.new("TextLabel")
titreVentes.Size = UDim2.new(1, -30, 0, 18)
titreVentes.Position = UDim2.new(0.5, 7, 0, 232)
titreVentes.BackgroundTransparency = 1
titreVentes.TextColor3 = Color3.fromRGB(255, 215, 90)
titreVentes.TextSize = 13
titreVentes.Font = Enum.Font.GothamBold
titreVentes.TextXAlignment = Enum.TextXAlignment.Left
titreVentes.Text = "Reventes (paye -> vendu)"
titreVentes.Parent = cadreStats

local listeVentes = Instance.new("ScrollingFrame")
listeVentes.Size = UDim2.new(0.5, -22, 0, 140)
listeVentes.Position = UDim2.new(0.5, 7, 0, 252)
listeVentes.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
listeVentes.BorderSizePixel = 0
listeVentes.ScrollBarThickness = 4
listeVentes.CanvasSize = UDim2.new(0, 0, 0, 0)
listeVentes.Parent = cadreStats
arrondir(listeVentes, 6)

local function viderListe(cadre)
	for _, enfant in ipairs(cadre:GetChildren()) do
		if enfant:IsA("TextLabel") then
			enfant:Destroy()
		end
	end
end

local function remplirListe(cadre, lignes, couleurTexte)
	viderListe(cadre)
	for index, ligne in ipairs(lignes) do
		local etiquette = Instance.new("TextLabel")
		etiquette.Size = UDim2.new(1, -10, 0, 20)
		etiquette.Position = UDim2.new(0, 5, 0, (index - 1) * 20)
		etiquette.BackgroundTransparency = 1
		etiquette.TextColor3 = couleurTexte
		etiquette.TextSize = 12
		etiquette.Font = Enum.Font.Gotham
		etiquette.TextXAlignment = Enum.TextXAlignment.Left
		etiquette.TextTruncate = Enum.TextTruncate.AtEnd
		etiquette.Text = ligne
		etiquette.Parent = cadre
	end
	cadre.CanvasSize = UDim2.new(0, 0, 0, #lignes * 20)
end

local function viderGraphique()
	for _, enfant in ipairs(cadreGraphique:GetChildren()) do
		if enfant:IsA("Frame") then
			enfant:Destroy()
		end
	end
end

local function rafraichirStats()
	task.spawn(function()
		local ok, resultat = pcall(function()
			return RemoteProgression:InvokeServer("info")
		end)
		if not ok or not resultat or not resultat.ok then
			return
		end
		local stats = resultat.stats or {}
		labelStatsGlobal.Text = string.format(
			"Collecte totale : %s $  |  Depenses : %s $  |  Reventes : %s $",
			formatMontant(stats.totalCollecte or 0),
			formatMontant(stats.totalDepense or 0),
			formatMontant(stats.totalRevente or 0)
		)
		-- graphique (on ne supprime que les barres, pas le titre)
		viderGraphique()
		local histoire = stats.histoire or {}
		if #histoire >= 2 then
			local minimum, maximum = math.min(unpack(histoire)), math.max(unpack(histoire))
			if maximum - minimum < 1 then
				maximum = minimum + 1
			end
			for index, valeur in ipairs(histoire) do
				local hauteur = math.clamp((valeur - minimum) / (maximum - minimum), 0.04, 1)
				local barre = Instance.new("Frame")
				barre.BackgroundColor3 = Color3.fromRGB(90, 180, 250)
				barre.BorderSizePixel = 0
				barre.AnchorPoint = Vector2.new(0, 1)
				barre.Position = UDim2.new((index - 1) / #histoire, 1, 1, -2)
				barre.Size = UDim2.new(1 / #histoire, -2, hauteur * 0.85, 0)
				barre.Parent = cadreGraphique
			end
		end
		-- journal
		local lignesJournal = {}
		for _, entree in ipairs(resultat.journal or {}) do
			table.insert(lignesJournal, os.date("%H:%M", entree.t or os.time()) .. "  " .. tostring(entree.txt))
		end
		remplirListe(listeJournal, #lignesJournal > 0 and lignesJournal or {"Aucune activite pour le moment."}, Color3.fromRGB(200, 210, 230))
		-- historique de revente
		local lignesVentes = {}
		for _, vente in ipairs(resultat.historiqueVentes or {}) do
			local gain = (vente.vendu or 0) - (vente.paye or 0)
			local couleur = gain >= 0 and "+" or ""
			table.insert(lignesVentes, string.format("%s : %s -> %s (%s%s $)", tostring(vente.nom), formatMontant(vente.paye or 0), formatMontant(vente.vendu or 0), couleur, formatMontant(gain)))
		end
		remplirListe(listeVentes, #lignesVentes > 0 and lignesVentes or {"Aucune revente pour le moment."}, Color3.fromRGB(200, 210, 230))
	end)
end

boutonStats.MouseButton1Click:Connect(function()
	basculer(cadreStats)
	if cadreStats.Visible then
		rafraichirStats()
	end
end)

boutonCarte.MouseButton1Click:Connect(basculerCarte)

boutonLangue.MouseButton1Click:Connect(function()
	langueIndex = (langueIndex % #LANGUES) + 1
	appliquerLangue()
end)

-- ---------- Mode performances pour petites configs (feature 78)
local modePerf = false
boutonPerf.MouseButton1Click:Connect(function()
	modePerf = not modePerf
	local eclairage = game:GetService("Lighting")
	eclairage.GlobalShadows = not modePerf
	if modePerf then
		eclairage.FogEnd = 100000
		eclairage.Bloom.Enabled = false
		eclairage.SunRays.Enabled = false
	else
		eclairage.Bloom.Enabled = true
		eclairage.SunRays.Enabled = true
	end
	local villeDossier = workspace:FindFirstChild("Ville")
	if villeDossier then
		local meteo = villeDossier:FindFirstChild("Ville_Meteo")
		if meteo then
			meteo.Parent = modePerf and nil or villeDossier
		end
		local foules = villeDossier:FindFirstChild("Foules")
		if foules then
			foules.Parent = modePerf and nil or villeDossier
		end
	end
	afficherNotification(modePerf and "Mode performances active (ombres et decor desactives)." or "Graphismes restaures.", true)
end)

-- ---------- Masquer les autres joueurs (feature 79)
local joueursMasques = false
boutonJoueurs.MouseButton1Click:Connect(function()
	joueursMasques = not joueursMasques
	afficherNotification(joueursMasques and "Autres joueurs masques." or "Autres joueurs visibles.", true)
end)

RunServiceV4.RenderStepped:Connect(function()
	if joueursMasques then
		for _, autreJoueur in ipairs(Players:GetPlayers()) do
			if autreJoueur ~= joueur and autreJoueur.Character then
				for _, descendant in ipairs(autreJoueur.Character:GetDescendants()) do
					if descendant:IsA("BasePart") or descendant:IsA("Decal") then
						descendant.LocalTransparencyModifier = 1
					end
				end
			end
		end
	end
end)

-- ---------- Vue drone / cinema (feature 71)
local vueDrone = false
local angleDrone = 0

UserInputServiceV4.InputBegan:Connect(function(entree, traite)
	if traite then
		return
	end
	if entree.KeyCode == Enum.KeyCode.C then
		vueDrone = not vueDrone
		if vueDrone then
			cameraV4.CameraType = Enum.CameraType.Scriptable
			afficherNotification("Vue drone : C pour revenir a la camera normale.", true)
		else
			cameraV4.CameraType = Enum.CameraType.Custom
		end
	elseif entree.KeyCode == Enum.KeyCode.M then
		basculerCarte()
	end
end)

RunServiceV4.RenderStepped:Connect(function(delta)
	if vueDrone then
		angleDrone = angleDrone + delta * 0.12
		local centre = Vector3.new(0, 120, 60)
		local position = centre + Vector3.new(math.cos(angleDrone) * 180, math.sin(angleDrone * 0.7) * 20, math.sin(angleDrone) * 180)
		cameraV4.CFrame = CFrame.lookAt(position, centre + Vector3.new(0, -40, 0))
	end
end)

-- bouton retour au drone : clic gauche quitte la vue drone
UserInputServiceV4.InputBegan:Connect(function(entree, traite)
	if not traite and entree.UserInputType == Enum.UserInputType.MouseButton1 and vueDrone then
		vueDrone = false
		cameraV4.CameraType = Enum.CameraType.Custom
	end
end)

-- applique la langue de depart
appliquerLangue()

-- ============================================================ v5 : bandeau du tutoriel de depart
local OBJECTIFS_TUTORIEL = {
	[0] = "TUTORIEL (1/3) : va sur un socle GRIS du Quartier Populaire (nord) et appuie sur E pour acheter ta premiere Maison (1 000 $).",
	[1] = "TUTORIEL (2/3) : attends que le loyer s'accumule puis appuie sur E devant ton batiment pour le COLLECTER.",
	[2] = "TUTORIEL (3/3) : appuie sur T devant ton batiment pour l'AMELIORER (+50 % de loyer).",
}

local bandeauTutoriel = Instance.new("Frame")
bandeauTutoriel.Size = UDim2.new(0, 560, 0, 34)
bandeauTutoriel.Position = UDim2.new(0.5, -280, 0, 48)
bandeauTutoriel.BackgroundColor3 = Color3.fromRGB(35, 48, 70)
bandeauTutoriel.BackgroundTransparency = 0.1
bandeauTutoriel.BorderSizePixel = 0
bandeauTutoriel.Visible = false
bandeauTutoriel.Parent = gui
arrondir(bandeauTutoriel, 10)

local texteTutoriel = Instance.new("TextLabel")
texteTutoriel.Size = UDim2.new(1, -20, 1, 0)
texteTutoriel.Position = UDim2.new(0, 10, 0, 0)
texteTutoriel.BackgroundTransparency = 1
texteTutoriel.TextColor3 = Color3.fromRGB(255, 230, 150)
texteTutoriel.TextSize = 14
texteTutoriel.Font = Enum.Font.GothamBold
texteTutoriel.TextWrapped = true
texteTutoriel.Text = ""
texteTutoriel.Parent = bandeauTutoriel

task.spawn(function()
	while true do
		local ok, resultat = pcall(function()
			return RemoteProgression:InvokeServer("info")
		end)
		if ok and resultat and resultat.ok then
			local tut = resultat.tutoriel or {}
			if tut.fait then
				bandeauTutoriel.Visible = false
				break
			else
				bandeauTutoriel.Visible = true
				texteTutoriel.Text = OBJECTIFS_TUTORIEL[tut.etape or 0] or ""
			end
		end
		task.wait(4)
	end
end)

-- ============================================================ v6 : menu de construction sur les terrains vides
local RemoteConstruire = remotes:WaitForChild("Construire")

local cadreConstruire, titreConstruire = creerCadre(440, 440)
titreConstruire.Text = "CONSTRUIRE — TERRAIN VIDE"
table.insert(cadres, cadreConstruire)

local listeConstruire = Instance.new("ScrollingFrame")
listeConstruire.Size = UDim2.new(1, -30, 1, -90)
listeConstruire.Position = UDim2.new(0, 15, 0, 42)
listeConstruire.BackgroundTransparency = 1
listeConstruire.BorderSizePixel = 0
listeConstruire.ScrollBarThickness = 6
listeConstruire.CanvasSize = UDim2.new(0, 0, 0, 0)
listeConstruire.Parent = cadreConstruire
local dispositionConstruire = Instance.new("UIListLayout")
dispositionConstruire.Padding = UDim.new(0, 6)
dispositionConstruire.SortOrder = Enum.SortOrder.LayoutOrder
dispositionConstruire.Parent = listeConstruire

local etiquetteConseil = Instance.new("TextLabel")
etiquetteConseil.Size = UDim2.new(1, -30, 0, 30)
etiquetteConseil.Position = UDim2.new(0, 15, 1, -38)
etiquetteConseil.BackgroundTransparency = 1
etiquetteConseil.TextColor3 = Color3.fromRGB(200, 210, 230)
etiquetteConseil.TextSize = 12
etiquetteConseil.Font = Enum.Font.Gotham
etiquetteConseil.TextWrapped = true
etiquetteConseil.Text = "Choisis un batiment a construire sur ton terrain. Le prix suit le marche !"
etiquetteConseil.Parent = cadreConstruire

local boutonFermerConstruire = Instance.new("TextButton")
boutonFermerConstruire.Size = UDim2.new(0, 90, 0, 28)
boutonFermerConstruire.Position = UDim2.new(1, -100, 0, 6)
boutonFermerConstruire.BackgroundColor3 = Color3.fromRGB(200, 70, 70)
boutonFermerConstruire.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonFermerConstruire.TextSize = 13
boutonFermerConstruire.Font = Enum.Font.GothamBold
boutonFermerConstruire.Text = "Fermer"
boutonFermerConstruire.Parent = cadreConstruire
arrondir(boutonFermerConstruire, 8)
boutonFermerConstruire.MouseButton1Click:Connect(function()
	cadreConstruire.Visible = false
end)

local indexParcelleConstruire = nil
local catalogueConstruit = false

local function chargerCatalogue()
	if catalogueConstruit then
		return
	end
	local ok, resultat = pcall(function()
		return RemoteConstruire:InvokeServer("liste")
	end)
	if not ok or not resultat or not resultat.ok then
		return
	end
	catalogueConstruit = true
	for ordre, t in ipairs(resultat.liste or {}) do
		local boutonB = Instance.new("TextButton")
		boutonB.Size = UDim2.new(1, -10, 0, 46)
		boutonB.BackgroundColor3 = Color3.fromRGB(40, 45, 58)
		boutonB.TextColor3 = Color3.fromRGB(235, 240, 250)
		boutonB.TextSize = 13
		boutonB.Font = Enum.Font.GothamBold
		boutonB.Text = t.nom .. "\n" .. formatMontant(t.prix) .. " $  -  " .. formatMontant(t.revenu) .. " $/min"
		boutonB.LayoutOrder = ordre
		boutonB.Parent = listeConstruire
		arrondir(boutonB, 8)
		local idType = t.id
		boutonB.MouseButton1Click:Connect(function()
			if not indexParcelleConstruire then
				return
			end
			local bon, reponse = pcall(function()
				return RemoteConstruire:InvokeServer("construire", indexParcelleConstruire, idType)
			end)
			if bon and reponse then
				afficherNotification(reponse.message or "", reponse.ok)
				if reponse.ok then
					cadreConstruire.Visible = false
				end
			end
		end)
	end
	listeConstruire.CanvasSize = UDim2.new(0, 0, 0, #resultat.liste * 52 + 10)
end

local function ouvrirMenuConstruire(indexParcelle)
	indexParcelleConstruire = indexParcelle
	chargerCatalogue()
	basculer(cadreConstruire)
end

-- le serveur ouvre le menu quand on declenche le prompt E d'un terrain vide
RemoteEffet.OnClientEvent:Connect(function(typeEffet, info)
	if typeEffet == "menuConstruire" then
		ouvrirMenuConstruire(tonumber(info))
	end
end)

-- ============================================================ v6 : nouveaux quartiers de l'est sur la mini-carte
table.insert(POS_PARCELLES, Vector3.new(185, 0, -60))
table.insert(POS_PARCELLES, Vector3.new(215, 0, -60))
table.insert(POS_PARCELLES, Vector3.new(245, 0, -60))
table.insert(POS_PARCELLES, Vector3.new(185, 0, 0))
table.insert(POS_PARCELLES, Vector3.new(215, 0, 0))
table.insert(POS_PARCELLES, Vector3.new(245, 0, 0))
table.insert(POS_PARCELLES, Vector3.new(185, 0, 60))
table.insert(POS_PARCELLES, Vector3.new(215, 0, 60))
table.insert(POS_PARCELLES, Vector3.new(245, 0, 60))
for _, pos in ipairs({
	Vector3.new(185, 0, -60), Vector3.new(215, 0, -60), Vector3.new(245, 0, -60),
	Vector3.new(185, 0, 0), Vector3.new(215, 0, 0), Vector3.new(245, 0, 0),
	Vector3.new(185, 0, 60), Vector3.new(215, 0, 60), Vector3.new(245, 0, 60),
}) do
	dessinerPoint(versCarte(pos.X, pos.Z), 7, Color3.fromRGB(90, 95, 110))
end
-- fin v6

-- ============================================================ v7 : contrats immobiliers
local boutonContrats = creerBouton("Contrats", UDim2.new(0, 12, 1, -408), Color3.fromRGB(160, 110, 60))
local cadreContrats, titreContrats = creerCadre(420, 360)
titreContrats.Text = "CONTRATS IMMOBILIERS"
table.insert(cadres, cadreContrats)

local texteContrat = Instance.new("TextLabel")
texteContrat.Size = UDim2.new(1, -36, 0, 110)
texteContrat.Position = UDim2.new(0, 18, 0, 44)
texteContrat.BackgroundTransparency = 1
texteContrat.TextColor3 = Color3.fromRGB(220, 225, 235)
texteContrat.TextSize = 14
texteContrat.Font = Enum.Font.Gotham
texteContrat.TextWrapped = true
texteContrat.TextYAlignment = Enum.TextYAlignment.Top
texteContrat.Text = "Chargement..."
texteContrat.Parent = cadreContrats

local texteProgression = Instance.new("TextLabel")
texteProgression.Size = UDim2.new(1, -36, 0, 30)
texteProgression.Position = UDim2.new(0, 18, 0, 160)
texteProgression.BackgroundTransparency = 1
texteProgression.TextColor3 = Color3.fromRGB(255, 215, 90)
texteProgression.TextSize = 16
texteProgression.Font = Enum.Font.GothamBold
texteProgression.Text = ""
texteProgression.Parent = cadreContrats

local texteRecompense = Instance.new("TextLabel")
texteRecompense.Size = UDim2.new(1, -36, 0, 26)
texteRecompense.Position = UDim2.new(0, 18, 0, 192)
texteRecompense.BackgroundTransparency = 1
texteRecompense.TextColor3 = Color3.fromRGB(140, 235, 150)
texteRecompense.TextSize = 14
texteRecompense.Font = Enum.Font.Gotham
texteRecompense.Text = ""
texteRecompense.Parent = cadreContrats

local boutonActionContrat = Instance.new("TextButton")
boutonActionContrat.Size = UDim2.new(0, 220, 0, 42)
boutonActionContrat.Position = UDim2.new(0.5, -110, 0, 250)
boutonActionContrat.BackgroundColor3 = Color3.fromRGB(60, 170, 90)
boutonActionContrat.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonActionContrat.TextSize = 15
boutonActionContrat.Font = Enum.Font.GothamBold
boutonActionContrat.Text = "Accepter"
boutonActionContrat.Parent = cadreContrats
arrondir(boutonActionContrat, 10)

local etatContrat = {numero = 0, fini = false, reclame = false}

local fonctionRafraichirContrats
fonctionRafraichirContrats = function()
	local ok, resultat = pcall(function()
		return RemoteProgression:InvokeServer("contrat")
	end)
	if not ok or not resultat or not resultat.ok then
		return
	end
	etatContrat.numero = resultat.numero or 0
	etatContrat.fini = resultat.fini or false
	etatContrat.reclame = resultat.reclame or false
	if resultat.termine then
		titreContrats.Text = "CONTRATS — TOUS TERMINES !"
		texteContrat.Text = "Bravo ! Tu as termine tous les contrats immobiliers de la ville. La Grande Roue et les quartiers t'attendent !"
		texteProgression.Text = ""
		texteRecompense.Text = ""
		boutonActionContrat.Visible = false
		return
	end
	titreContrats.Text = "CONTRATS " .. (resultat.numero or 0) .. "/" .. (resultat.total or 6)
	texteContrat.Text = resultat.texte or ""
	texteRecompense.Text = "Recompense : " .. formatMontant(resultat.recompense or 0) .. " $ + " .. (resultat.xp or 0) .. " XP"
	if resultat.fini and not resultat.reclame then
		texteProgression.Text = "CONTRAT TERMINE !"
		boutonActionContrat.Text = "Reclamer la recompense"
		boutonActionContrat.Visible = true
	elseif (resultat.numero or 0) > 0 then
		local unite = resultat.type == "richesse" and " $" or ""
		texteProgression.Text = "Progression : " .. tostring(resultat.progression or 0) .. " / " .. tostring(resultat.objectif or 0) .. unite
		boutonActionContrat.Text = "Contrat en cours..."
		boutonActionContrat.Visible = false
	else
		texteProgression.Text = "Aucun contrat actif."
		boutonActionContrat.Text = "Accepter ce contrat"
		boutonActionContrat.Visible = true
	end
end

boutonActionContrat.MouseButton1Click:Connect(function()
	local action = "accepter"
	if etatContrat.fini and not etatContrat.reclame then
		action = "reclamer"
	end
	pcall(function()
		return RemoteProgression:InvokeServer("contrat", action)
	end)
	fonctionRafraichirContrats()
end)

boutonContrats.MouseButton1Click:Connect(function()
	basculer(cadreContrats)
	fonctionRafraichirContrats()
end)

task.spawn(function()
	while true do
		task.wait(6)
		if cadreContrats.Visible then
			fonctionRafraichirContrats()
		end
	end
end)

-- ============================================================ v7 : quartier des loisirs sur la mini-carte
table.insert(POS_PARCELLES, Vector3.new(-105, 0, -200))
table.insert(POS_PARCELLES, Vector3.new(-63, 0, -200))
table.insert(POS_PARCELLES, Vector3.new(-21, 0, -200))
table.insert(POS_PARCELLES, Vector3.new(21, 0, -200))
table.insert(POS_PARCELLES, Vector3.new(63, 0, -200))
table.insert(POS_PARCELLES, Vector3.new(105, 0, -200))
for _, pos in ipairs({
	Vector3.new(-105, 0, -200), Vector3.new(-63, 0, -200), Vector3.new(-21, 0, -200),
	Vector3.new(21, 0, -200), Vector3.new(63, 0, -200), Vector3.new(105, 0, -200),
}) do
	dessinerPoint(versCarte(pos.X, pos.Z), 7, Color3.fromRGB(90, 95, 110))
end
-- fin v7

-- ============================================================ v8 : bourse immobiliere
local RemoteBourse = remotes:WaitForChild("Bourse")
local boutonBourse = creerBouton("Bourse", UDim2.new(1, -122, 1, -288), Color3.fromRGB(50, 120, 170))
local cadreBourse, titreBourse = creerCadre(460, 420)
titreBourse.Text = "BOURSE IMMOBILIERE"
table.insert(cadres, cadreBourse)

local listeBourse = Instance.new("ScrollingFrame")
listeBourse.Size = UDim2.new(1, -30, 1, -110)
listeBourse.Position = UDim2.new(0, 15, 0, 42)
listeBourse.BackgroundTransparency = 1
listeBourse.BorderSizePixel = 0
listeBourse.ScrollBarThickness = 6
listeBourse.CanvasSize = UDim2.new(0, 0, 0, 0)
listeBourse.Parent = cadreBourse
local dispositionBourse = Instance.new("UIListLayout")
dispositionBourse.Padding = UDim.new(0, 6)
dispositionBourse.Parent = listeBourse

local texteBourseInfo = Instance.new("TextLabel")
texteBourseInfo.Size = UDim2.new(1, -30, 0, 54)
texteBourseInfo.Position = UDim2.new(0, 15, 1, -62)
texteBourseInfo.BackgroundTransparency = 1
texteBourseInfo.TextColor3 = Color3.fromRGB(200, 210, 230)
texteBourseInfo.TextSize = 12
texteBourseInfo.Font = Enum.Font.Gotham
texteBourseInfo.TextWrapped = true
texteBourseInfo.TextYAlignment = Enum.TextYAlignment.Top
texteBourseInfo.Text = "Achete des actions des 10 quartiers : leur cours monte et descend avec le marche. Achetez bas, vendez haut !"
texteBourseInfo.Parent = cadreBourse

local boutonFermerBourse = Instance.new("TextButton")
boutonFermerBourse.Size = UDim2.new(0, 90, 0, 28)
boutonFermerBourse.Position = UDim2.new(1, -100, 0, 6)
boutonFermerBourse.BackgroundColor3 = Color3.fromRGB(200, 70, 70)
boutonFermerBourse.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonFermerBourse.TextSize = 13
boutonFermerBourse.Font = Enum.Font.GothamBold
boutonFermerBourse.Text = "Fermer"
boutonFermerBourse.Parent = cadreBourse
arrondir(boutonFermerBourse, 8)
boutonFermerBourse.MouseButton1Click:Connect(function()
	cadreBourse.Visible = false
end)

local function actionBourse(action, index)
	local bon, reponse = pcall(function()
		return RemoteBourse:InvokeServer(action, index, 10)
	end)
	if bon and reponse then
		afficherNotification(reponse.message or "", reponse.ok)
	end
end

local function rafraichirBourse()
	local ok, resultat = pcall(function()
		return RemoteBourse:InvokeServer("liste")
	end)
	if not ok or not resultat or not resultat.ok then
		return
	end
	for _, enfant in ipairs(listeBourse:GetChildren()) do
		if not enfant:IsA("UIListLayout") then
			enfant:Destroy()
		end
	end
	for index, ligne in ipairs(resultat.liste or {}) do
		local rangee = Instance.new("Frame")
		rangee.Size = UDim2.new(1, -10, 0, 46)
		rangee.BackgroundColor3 = Color3.fromRGB(40, 45, 58)
		rangee.BorderSizePixel = 0
		rangee.LayoutOrder = index
		rangee.Parent = listeBourse
		arrondir(rangee, 8)
		local etiquette = Instance.new("TextLabel")
		etiquette.Size = UDim2.new(0.5, 0, 1, 0)
		etiquette.Position = UDim2.new(0, 10, 0, 0)
		etiquette.BackgroundTransparency = 1
		etiquette.TextColor3 = Color3.fromRGB(235, 240, 250)
		etiquette.TextSize = 12
		etiquette.Font = Enum.Font.GothamBold
		etiquette.TextXAlignment = Enum.TextXAlignment.Left
		etiquette.TextWrapped = true
		local fleche = (ligne.variation or 0) >= 0 and "+" or ""
		etiquette.Text = ligne.nom .. "\n" .. formatMontant(ligne.prix) .. " $ (" .. fleche .. tostring(ligne.variation) .. " %)  x" .. tostring(ligne.actions or 0)
		etiquette.Parent = rangee
		local boutonAcheterB = Instance.new("TextButton")
		boutonAcheterB.Size = UDim2.new(0, 84, 0, 30)
		boutonAcheterB.Position = UDim2.new(1, -180, 0.5, -15)
		boutonAcheterB.BackgroundColor3 = Color3.fromRGB(60, 170, 90)
		boutonAcheterB.TextColor3 = Color3.fromRGB(255, 255, 255)
		boutonAcheterB.TextSize = 12
		boutonAcheterB.Font = Enum.Font.GothamBold
		boutonAcheterB.Text = "Acheter 10"
		boutonAcheterB.Parent = rangee
		arrondir(boutonAcheterB, 8)
		boutonAcheterB.MouseButton1Click:Connect(function()
			actionBourse("acheter", index)
			rafraichirBourse()
		end)
		local boutonVendreB = Instance.new("TextButton")
		boutonVendreB.Size = UDim2.new(0, 84, 0, 30)
		boutonVendreB.Position = UDim2.new(1, -90, 0.5, -15)
		boutonVendreB.BackgroundColor3 = Color3.fromRGB(200, 130, 50)
		boutonVendreB.TextColor3 = Color3.fromRGB(255, 255, 255)
		boutonVendreB.TextSize = 12
		boutonVendreB.Font = Enum.Font.GothamBold
		boutonVendreB.Text = "Vendre 10"
		boutonVendreB.Parent = rangee
		arrondir(boutonVendreB, 8)
		boutonVendreB.MouseButton1Click:Connect(function()
			actionBourse("vendre", index)
			rafraichirBourse()
		end)
	end
	listeBourse.CanvasSize = UDim2.new(0, 0, 0, #(resultat.liste or {}) * 52 + 10)
end

boutonBourse.MouseButton1Click:Connect(function()
	basculer(cadreBourse)
	rafraichirBourse()
end)

task.spawn(function()
	while true do
		task.wait(10)
		if cadreBourse.Visible then
			rafraichirBourse()
		end
	end
end)

-- ============================================================ v8 : panneau Admin (code secret)
local RemoteAdmin = remotes:WaitForChild("Admin")
local boutonAdmin = creerBouton("Admin", UDim2.new(0, 12, 1, -448), Color3.fromRGB(180, 60, 60))
boutonAdmin.Visible = false
local cadreAdmin, titreAdmin = creerCadre(380, 1060)
titreAdmin.Text = "PANNEAU ADMIN"
table.insert(cadres, cadreAdmin)
local texteAdminInfo = Instance.new("TextLabel")
texteAdminInfo.Size = UDim2.new(1, -36, 0, 40)
texteAdminInfo.Position = UDim2.new(0, 18, 0, 40)
texteAdminInfo.BackgroundTransparency = 1
texteAdminInfo.TextColor3 = Color3.fromRGB(255, 150, 150)
texteAdminInfo.TextSize = 13
texteAdminInfo.Font = Enum.Font.Gotham
texteAdminInfo.TextWrapped = true
texteAdminInfo.Text = "Pouvoirs speciaux actifs !"
texteAdminInfo.Parent = cadreAdmin
local function boutonAdminAction(texte, action, posY, couleur)
	local boutonA = Instance.new("TextButton")
	boutonA.Size = UDim2.new(1, -60, 0, 44)
	boutonA.Position = UDim2.new(0.5, 0, 0, posY)
	boutonA.AnchorPoint = Vector2.new(0.5, 0)
	boutonA.BackgroundColor3 = couleur
	boutonA.TextColor3 = Color3.fromRGB(255, 255, 255)
	boutonA.TextSize = 14
	boutonA.Font = Enum.Font.GothamBold
	boutonA.Text = texte
	boutonA.Parent = cadreAdmin
	arrondir(boutonA, 10)
	boutonA.MouseButton1Click:Connect(function()
		local bon, reponse = pcall(function()
			return RemoteAdmin:InvokeServer(action)
		end)
		if bon and reponse then
			afficherNotification(reponse.message or "", reponse.ok)
		end
	end)
end
boutonAdminAction("+100 000 000 $", "argent", 100, Color3.fromRGB(60, 170, 90))
boutonAdminAction("+1 reincarnation", "reincarnation", 156, Color3.fromRGB(170, 90, 220))
boutonAdminAction("Fete dans toute la ville", "fete", 212, Color3.fromRGB(220, 140, 50))

joueur:GetAttributeChangedSignal("Admin"):Connect(function()
	local actif = joueur:GetAttribute("Admin") == true
	boutonAdmin.Visible = actif
	if actif then
		afficherNotification("ADMIN : panneau debloque !", true)
	end
end)
if joueur:GetAttribute("Admin") == true then
	boutonAdmin.Visible = true
end
boutonAdmin.MouseButton1Click:Connect(function()
	basculer(cadreAdmin)
end)

-- ============================================================ v8 : nouveaux quartiers sur la mini-carte
for _, pos in ipairs({
	Vector3.new(180, 0, -215), Vector3.new(215, 0, -215), Vector3.new(250, 0, -215),
	Vector3.new(180, 0, -180), Vector3.new(215, 0, -180), Vector3.new(250, 0, -180),
	Vector3.new(180, 0, 180), Vector3.new(215, 0, 180), Vector3.new(250, 0, 180),
	Vector3.new(180, 0, 225), Vector3.new(215, 0, 225), Vector3.new(250, 0, 225),
}) do
	table.insert(POS_PARCELLES, pos)
	dessinerPoint(versCarte(pos.X, pos.Z), 7, Color3.fromRGB(90, 95, 110))
end
-- fin v8

-- ============================================================ v9 : telephone in-game (touche P)
local boutonTelephone = creerBouton("Telephone (P)", UDim2.new(1, -122, 1, -328), Color3.fromRGB(60, 60, 75))
local cadreTelephone, titreTelephone = creerCadre(340, 470)
titreTelephone.Text = "TELEPHONE"
table.insert(cadres, cadreTelephone)

-- ecran du telephone : heure, meteo, stats
local ecranTelephone = Instance.new("Frame")
ecranTelephone.Size = UDim2.new(1, -24, 0, 130)
ecranTelephone.Position = UDim2.new(0, 12, 0, 40)
ecranTelephone.BackgroundColor3 = Color3.fromRGB(15, 18, 25)
ecranTelephone.BorderSizePixel = 0
ecranTelephone.Parent = cadreTelephone
arrondir(ecranTelephone, 10)

local texteHeure = Instance.new("TextLabel")
texteHeure.Size = UDim2.new(1, -16, 0, 34)
texteHeure.Position = UDim2.new(0, 8, 0, 6)
texteHeure.BackgroundTransparency = 1
texteHeure.TextColor3 = Color3.fromRGB(140, 220, 255)
texteHeure.TextSize = 20
texteHeure.Font = Enum.Font.GothamBold
texteHeure.TextXAlignment = Enum.TextXAlignment.Left
texteHeure.Text = "Il est 12 h 00"
texteHeure.Parent = ecranTelephone

local texteMeteoTel = Instance.new("TextLabel")
texteMeteoTel.Size = UDim2.new(1, -16, 0, 26)
texteMeteoTel.Position = UDim2.new(0, 8, 0, 42)
texteMeteoTel.BackgroundTransparency = 1
texteMeteoTel.TextColor3 = Color3.fromRGB(200, 210, 230)
texteMeteoTel.TextSize = 14
texteMeteoTel.Font = Enum.Font.Gotham
texteMeteoTel.TextXAlignment = Enum.TextXAlignment.Left
texteMeteoTel.Text = "Meteo : clair"
texteMeteoTel.Parent = ecranTelephone

local texteRicheTel = Instance.new("TextLabel")
texteRicheTel.Size = UDim2.new(1, -16, 0, 26)
texteRicheTel.Position = UDim2.new(0, 8, 0, 70)
texteRicheTel.BackgroundTransparency = 1
texteRicheTel.TextColor3 = Color3.fromRGB(140, 235, 150)
texteRicheTel.TextSize = 14
texteRicheTel.Font = Enum.Font.GothamBold
texteRicheTel.TextXAlignment = Enum.TextXAlignment.Left
texteRicheTel.Text = "Argent : 0 $"
texteRicheTel.Parent = ecranTelephone

local texteRevenuTel = Instance.new("TextLabel")
texteRevenuTel.Size = UDim2.new(1, -16, 0, 26)
texteRevenuTel.Position = UDim2.new(0, 8, 0, 96)
texteRevenuTel.BackgroundTransparency = 1
texteRevenuTel.TextColor3 = Color3.fromRGB(255, 215, 90)
texteRevenuTel.TextSize = 14
texteRevenuTel.Font = Enum.Font.Gotham
texteRevenuTel.TextXAlignment = Enum.TextXAlignment.Left
texteRevenuTel.Text = "Revenu : 0 $/min"
texteRevenuTel.Parent = ecranTelephone

-- raccourcis vers les panneaux
local RACCOURCIS_TEL = {
	{"Banque", cadreBanque, Color3.fromRGB(50, 140, 90)},
	{"Bourse", cadreBourse, Color3.fromRGB(50, 120, 170)},
	{"Contrats", cadreContrats, Color3.fromRGB(160, 110, 60)},
	{"Stats", cadreStats, Color3.fromRGB(60, 160, 190)},
	{"Carte", cadreCarte, Color3.fromRGB(110, 130, 80)},
	{"Classement", cadreClassement, Color3.fromRGB(150, 110, 200)},
	{"Progression", cadreProgression, Color3.fromRGB(200, 140, 50)},
	{"Codes", cadreCodes, Color3.fromRGB(120, 120, 140)},
}
for indexTel, raccourci in ipairs(RACCOURCIS_TEL) do
	local colonne = (indexTel - 1) % 2
	local rangee = math.floor((indexTel - 1) / 2)
	local boutonR = Instance.new("TextButton")
	boutonR.Size = UDim2.new(0.5, -18, 0, 44)
	boutonR.Position = UDim2.new(colonne * 0.5, 12, 0, 186 + rangee * 52)
	boutonR.BackgroundColor3 = raccourci[3]
	boutonR.TextColor3 = Color3.fromRGB(255, 255, 255)
	boutonR.TextSize = 13
	boutonR.Font = Enum.Font.GothamBold
	boutonR.Text = raccourci[1]
	boutonR.Parent = cadreTelephone
	arrondir(boutonR, 10)
	local cadreCible = raccourci[2]
	boutonR.MouseButton1Click:Connect(function()
		cadreTelephone.Visible = false
		basculer(cadreCible)
	end)
end

local fonctionMajTelephone
fonctionMajTelephone = function()
	local lighting = game:GetService("Lighting")
	local heure = math.floor(lighting.ClockTime)
	local minute = math.floor((lighting.ClockTime - heure) * 60)
	texteHeure.Text = "Il est " .. heure .. " h " .. string.format("%02d", minute)
	texteMeteoTel.Text = "Meteo : " .. tostring((infoMondeV4 and infoMondeV4.meteo) or "clair")
	local stats = joueur:FindFirstChild("leaderstats")
	if stats then
		local argentV = stats:FindFirstChild("Argent")
		if argentV then
			texteRicheTel.Text = "Argent : " .. formatMontant(argentV.Value) .. " $"
		end
	end
end

task.spawn(function()
	while true do
		task.wait(2)
		if cadreTelephone.Visible then
			fonctionMajTelephone()
		end
	end
end)

boutonTelephone.MouseButton1Click:Connect(function()
	basculer(cadreTelephone)
	fonctionMajTelephone()
end)

local UserInputServiceTel = game:GetService("UserInputService")
UserInputServiceTel.InputBegan:Connect(function(entree, traite)
	if traite then
		return
	end
	if entree.KeyCode == Enum.KeyCode.P then
		basculer(cadreTelephone)
		fonctionMajTelephone()
	end
end)
-- fin v9

-- ============================================================ v10 : nouvelles commandes du panneau Admin
boutonAdminAction("Boost x2 (10 min)", "boost", 268, Color3.fromRGB(230, 130, 50))
boutonAdminAction("Remplir mes usines", "usines", 324, Color3.fromRGB(120, 140, 160))
boutonAdminAction("Bourse : cours +20 %", "bourse", 380, Color3.fromRGB(50, 120, 170))
boutonAdminAction("10 cristaux dans le desert", "cristaux", 436, Color3.fromRGB(150, 100, 220))
boutonAdminAction("Basculer jour / nuit", "cycle", 492, Color3.fromRGB(90, 90, 140))

-- ============================================================ v10 : nouvelles villes et usines sur la mini-carte
for _, pos in ipairs({
	Vector3.new(180, 0, -163), Vector3.new(215, 0, -163), Vector3.new(250, 0, -163),
	Vector3.new(-290, 60, -30), Vector3.new(-230, 60, -30), Vector3.new(-260, 60, 30),
	Vector3.new(290, 100, -290), Vector3.new(350, 100, -290),
	Vector3.new(290, 100, -350), Vector3.new(350, 100, -350),
}) do
	table.insert(POS_PARCELLES, pos)
	dessinerPoint(versCarte(pos.X, pos.Z), 7, Color3.fromRGB(90, 95, 110))
end
-- fin v10

-- ============================================================ v11 : centre d'affaires, agents immobiliers, objectifs, actualites
-- mini-carte : parcelles 75 a 78 (centre d'affaires a l'est)
for _, pos in ipairs({
	Vector3.new(310, 0, -30), Vector3.new(310, 0, 30),
	Vector3.new(350, 0, -30), Vector3.new(350, 0, 30),
}) do
	table.insert(POS_PARCELLES, pos)
	dessinerPoint(versCarte(pos.X, pos.Z), 7, Color3.fromRGB(90, 95, 110))
end

-- bandeau d'actualites economiques sous le bandeau principal
local bandeauActus = Instance.new("Frame")
bandeauActus.AnchorPoint = Vector2.new(0.5, 0)
bandeauActus.Position = UDim2.new(0.5, 0, 0, 46)
bandeauActus.Size = UDim2.new(0, 480, 0, 26)
bandeauActus.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
bandeauActus.BackgroundTransparency = 0.25
bandeauActus.BorderSizePixel = 0
bandeauActus.Parent = gui
arrondir(bandeauActus, 8)

local labelActus = Instance.new("TextLabel")
labelActus.Size = UDim2.new(1, -20, 1, 0)
labelActus.Position = UDim2.new(0, 10, 0, 0)
labelActus.BackgroundTransparency = 1
labelActus.TextColor3 = Color3.fromRGB(255, 220, 130)
labelActus.TextSize = 13
labelActus.Font = Enum.Font.Gotham
labelActus.TextTruncate = Enum.TextTruncate.AtEnd
labelActus.Text = "Actualites : bienvenue dans la ville !"
labelActus.Parent = bandeauActus

RemoteInfoMonde.OnClientEvent:Connect(function(info)
	if info and info.actus then
		labelActus.Text = "Actu : " .. tostring(info.actus)
	end
end)

-- boutons de la colonne droite
local boutonAgents = creerBouton("Agents", UDim2.new(1, -122, 1, -368), Color3.fromRGB(120, 90, 180))
local boutonObjectifs = creerBouton("Objectifs", UDim2.new(1, -122, 1, -408), Color3.fromRGB(50, 150, 120))

-- ---------- panneau Agents immobiliers ----------
local cadreAgents, titreAgents = creerCadre(400, 360)
titreAgents.Text = "AGENTS IMMOBILIERS"
table.insert(cadres, cadreAgents)

local rafraichirAgents -- declare d'abord (utilise dans les boutons ci-dessous)
local rafraichirObjectifs

local texteAgentsIntro = Instance.new("TextLabel")
texteAgentsIntro.Size = UDim2.new(1, -30, 0, 44)
texteAgentsIntro.Position = UDim2.new(0, 15, 0, 42)
texteAgentsIntro.BackgroundTransparency = 1
texteAgentsIntro.TextColor3 = Color3.fromRGB(200, 205, 220)
texteAgentsIntro.TextSize = 13
texteAgentsIntro.Font = Enum.Font.Gotham
texteAgentsIntro.TextWrapped = true
texteAgentsIntro.Text = "Embauche des agents : ils encaissent automatiquement tous tes loyers prets, meme quand tu es loin !"
texteAgentsIntro.Parent = cadreAgents

local rangeesAgents = {}
for i = 1, 3 do
	local rangee = Instance.new("Frame")
	rangee.Size = UDim2.new(1, -30, 0, 70)
	rangee.Position = UDim2.new(0, 15, 0, 96 + (i - 1) * 78)
	rangee.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
	rangee.BorderSizePixel = 0
	rangee.Parent = cadreAgents
	arrondir(rangee, 10)

	local nomAgent = Instance.new("TextLabel")
	nomAgent.Size = UDim2.new(1, -16, 0, 26)
	nomAgent.Position = UDim2.new(0, 8, 0, 4)
	nomAgent.BackgroundTransparency = 1
	nomAgent.TextColor3 = Color3.fromRGB(255, 255, 255)
	nomAgent.TextSize = 15
	nomAgent.Font = Enum.Font.GothamBold
	nomAgent.TextXAlignment = Enum.TextXAlignment.Left
	nomAgent.Text = "Agent"
	nomAgent.Parent = rangee

	local descAgent = Instance.new("TextLabel")
	descAgent.Size = UDim2.new(1, -186, 0, 34)
	descAgent.Position = UDim2.new(0, 8, 0, 30)
	descAgent.BackgroundTransparency = 1
	descAgent.TextColor3 = Color3.fromRGB(170, 175, 190)
	descAgent.TextSize = 12
	descAgent.Font = Enum.Font.Gotham
	descAgent.TextWrapped = true
	descAgent.TextXAlignment = Enum.TextXAlignment.Left
	descAgent.Text = ""
	descAgent.Parent = rangee

	local boutonEmbaucher = Instance.new("TextButton")
	boutonEmbaucher.Size = UDim2.new(0, 170, 0, 32)
	boutonEmbaucher.Position = UDim2.new(1, -178, 0, 19)
	boutonEmbaucher.BackgroundColor3 = Color3.fromRGB(120, 90, 180)
	boutonEmbaucher.TextColor3 = Color3.fromRGB(255, 255, 255)
	boutonEmbaucher.TextSize = 13
	boutonEmbaucher.Font = Enum.Font.GothamBold
	boutonEmbaucher.Text = "Embaucher"
	boutonEmbaucher.Parent = rangee
	arrondir(boutonEmbaucher, 8)

	boutonEmbaucher.MouseButton1Click:Connect(function()
		local bon, reponse = pcall(function()
			return RemoteProgression:InvokeServer("agents", i)
		end)
		if bon and reponse then
			afficherNotification(reponse.message or "", reponse.ok)
			rafraichirAgents()
		end
	end)

	rangeesAgents[i] = {nom = nomAgent, desc = descAgent, bouton = boutonEmbaucher}
end

rafraichirAgents = function()
	local bon, reponse = pcall(function()
		return RemoteProgression:InvokeServer("agents")
	end)
	if bon and reponse and reponse.agents then
		for i, infoAgent in ipairs(reponse.agents) do
			local rangee = rangeesAgents[i]
			if rangee then
				rangee.nom.Text = infoAgent.nom
				rangee.desc.Text = "Encaisse tous tes loyers toutes les " .. infoAgent.intervalle .. " s"
				if infoAgent.possede then
					rangee.bouton.Text = "Embauche"
					rangee.bouton.BackgroundColor3 = Color3.fromRGB(60, 150, 80)
				else
					rangee.bouton.Text = formatMontant(infoAgent.prix) .. " $"
					rangee.bouton.BackgroundColor3 = Color3.fromRGB(120, 90, 180)
				end
			end
		end
	end
end

boutonAgents.MouseButton1Click:Connect(function()
	basculer(cadreAgents)
	rafraichirAgents()
end)

-- ---------- panneau Objectifs de progression ----------
local cadreObjectifs, titreObjectifs = creerCadre(440, 470)
titreObjectifs.Text = "OBJECTIFS DE PROGRESSION"
table.insert(cadres, cadreObjectifs)

local listeObjectifs = Instance.new("ScrollingFrame")
listeObjectifs.Size = UDim2.new(1, -24, 1, -60)
listeObjectifs.Position = UDim2.new(0, 12, 0, 50)
listeObjectifs.BackgroundTransparency = 1
listeObjectifs.BorderSizePixel = 0
listeObjectifs.ScrollBarThickness = 6
listeObjectifs.AutomaticCanvasSize = Enum.AutomaticSize.Y
listeObjectifs.Parent = cadreObjectifs

local dispositionObjectifs = Instance.new("UIListLayout")
dispositionObjectifs.Padding = UDim.new(0, 8)
dispositionObjectifs.Parent = listeObjectifs

local rangeesObjectifs = {}
for i = 1, 10 do
	local carte = Instance.new("Frame")
	carte.Size = UDim2.new(1, -8, 0, 64)
	carte.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
	carte.BorderSizePixel = 0
	carte.Parent = listeObjectifs
	arrondir(carte, 10)

	local nomObjectif = Instance.new("TextLabel")
	nomObjectif.Size = UDim2.new(1, -180, 0, 22)
	nomObjectif.Position = UDim2.new(0, 8, 0, 4)
	nomObjectif.BackgroundTransparency = 1
	nomObjectif.TextColor3 = Color3.fromRGB(255, 220, 130)
	nomObjectif.TextSize = 14
	nomObjectif.Font = Enum.Font.GothamBold
	nomObjectif.TextXAlignment = Enum.TextXAlignment.Left
	nomObjectif.Text = "Objectif " .. i
	nomObjectif.Parent = carte

	local descObjectif = Instance.new("TextLabel")
	descObjectif.Size = UDim2.new(1, -180, 0, 32)
	descObjectif.Position = UDim2.new(0, 8, 0, 26)
	descObjectif.BackgroundTransparency = 1
	descObjectif.TextColor3 = Color3.fromRGB(180, 185, 200)
	descObjectif.TextSize = 12
	descObjectif.Font = Enum.Font.Gotham
	descObjectif.TextWrapped = true
	descObjectif.TextXAlignment = Enum.TextXAlignment.Left
	descObjectif.Text = ""
	descObjectif.Parent = carte

	local boutonReclamer = Instance.new("TextButton")
	boutonReclamer.Size = UDim2.new(0, 160, 0, 34)
	boutonReclamer.Position = UDim2.new(1, -168, 0, 15)
	boutonReclamer.BackgroundColor3 = Color3.fromRGB(50, 150, 120)
	boutonReclamer.TextColor3 = Color3.fromRGB(255, 255, 255)
	boutonReclamer.TextSize = 12
	boutonReclamer.Font = Enum.Font.GothamBold
	boutonReclamer.Text = ""
	boutonReclamer.Parent = carte
	arrondir(boutonReclamer, 8)

	boutonReclamer.MouseButton1Click:Connect(function()
		local bon, reponse = pcall(function()
			return RemoteProgression:InvokeServer("objectifs", i)
		end)
		if bon and reponse then
			afficherNotification(reponse.message or "", reponse.ok)
			rafraichirObjectifs()
		end
	end)

	rangeesObjectifs[i] = {nom = nomObjectif, desc = descObjectif, bouton = boutonReclamer}
end

rafraichirObjectifs = function()
	local bon, reponse = pcall(function()
		return RemoteProgression:InvokeServer("objectifs")
	end)
	if bon and reponse and reponse.objectifs then
		for i, infoObjectif in ipairs(reponse.objectifs) do
			local rangee = rangeesObjectifs[i]
			if rangee then
				rangee.nom.Text = infoObjectif.nom .. " (+" .. formatMontant(infoObjectif.recompense) .. " $)"
				rangee.desc.Text = infoObjectif.desc or ""
				if infoObjectif.etat == "reclame" then
					rangee.bouton.Text = "Reclame"
					rangee.bouton.BackgroundColor3 = Color3.fromRGB(70, 80, 95)
				elseif infoObjectif.etat == "pret" then
					rangee.bouton.Text = "RECLAMER !"
					rangee.bouton.BackgroundColor3 = Color3.fromRGB(240, 170, 40)
				else
					rangee.bouton.Text = "En cours..."
					rangee.bouton.BackgroundColor3 = Color3.fromRGB(60, 70, 85)
				end
			end
		end
	end
end

boutonObjectifs.MouseButton1Click:Connect(function()
	basculer(cadreObjectifs)
	rafraichirObjectifs()
end)

-- ---------- raccourcis Telephone (rangee supplementaire) ----------
local boutonTelAgents = Instance.new("TextButton")
boutonTelAgents.Size = UDim2.new(0.5, -18, 0, 44)
boutonTelAgents.Position = UDim2.new(0, 12, 0, 394)
boutonTelAgents.BackgroundColor3 = Color3.fromRGB(120, 90, 180)
boutonTelAgents.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonTelAgents.TextSize = 13
boutonTelAgents.Font = Enum.Font.GothamBold
boutonTelAgents.Text = "Agents"
boutonTelAgents.Parent = cadreTelephone
arrondir(boutonTelAgents, 10)
boutonTelAgents.MouseButton1Click:Connect(function()
	cadreTelephone.Visible = false
	basculer(cadreAgents)
	rafraichirAgents()
end)

local boutonTelObjectifs = Instance.new("TextButton")
boutonTelObjectifs.Size = UDim2.new(0.5, -18, 0, 44)
boutonTelObjectifs.Position = UDim2.new(0.5, 6, 0, 394)
boutonTelObjectifs.BackgroundColor3 = Color3.fromRGB(50, 150, 120)
boutonTelObjectifs.TextColor3 = Color3.fromRGB(255, 255, 255)
boutonTelObjectifs.TextSize = 13
boutonTelObjectifs.Font = Enum.Font.GothamBold
boutonTelObjectifs.Text = "Objectifs"
boutonTelObjectifs.Parent = cadreTelephone
arrondir(boutonTelObjectifs, 10)
boutonTelObjectifs.MouseButton1Click:Connect(function()
	cadreTelephone.Visible = false
	basculer(cadreObjectifs)
	rafraichirObjectifs()
end)
-- fin v11

-- ============================================================ v11 : nouvelles commandes du panneau Admin
boutonAdminAction("Pluie de meteorites", "meteore", 548, Color3.fromRGB(230, 130, 50))
boutonAdminAction("Embaucher mes 3 agents", "agents", 604, Color3.fromRGB(120, 90, 180))
boutonAdminAction("Accomplir tous les objectifs", "objectifs", 660, Color3.fromRGB(50, 150, 120))

-- ============================================================ v12 : panneau de vote de la ville
local cadreVote = Instance.new("Frame")
cadreVote.AnchorPoint = Vector2.new(1, 0)
cadreVote.Position = UDim2.new(1, -12, 0, 84)
cadreVote.Size = UDim2.new(0, 240, 0, 150)
cadreVote.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
cadreVote.BackgroundTransparency = 0.1
cadreVote.BorderSizePixel = 0
cadreVote.Visible = false
cadreVote.Parent = gui
arrondir(cadreVote, 12)

local titreVote = Instance.new("TextLabel")
titreVote.Size = UDim2.new(1, -16, 0, 26)
titreVote.Position = UDim2.new(0, 8, 0, 6)
titreVote.BackgroundTransparency = 1
titreVote.TextColor3 = Color3.fromRGB(255, 220, 130)
titreVote.TextSize = 15
titreVote.Font = Enum.Font.GothamBold
titreVote.Text = "VOTE DE LA VILLE"
titreVote.Parent = cadreVote

local labelTempsVote = Instance.new("TextLabel")
labelTempsVote.Size = UDim2.new(1, -16, 0, 18)
labelTempsVote.Position = UDim2.new(0, 8, 0, 30)
labelTempsVote.BackgroundTransparency = 1
labelTempsVote.TextColor3 = Color3.fromRGB(180, 185, 200)
labelTempsVote.TextSize = 12
labelTempsVote.Font = Enum.Font.Gotham
labelTempsVote.Text = ""
labelTempsVote.Parent = cadreVote

local boutonsVote = {}
for i = 1, 2 do
	local boutonV = Instance.new("TextButton")
	boutonV.Size = UDim2.new(1, -16, 0, 36)
	boutonV.Position = UDim2.new(0, 8, 0, 54 + (i - 1) * 42)
	boutonV.BackgroundColor3 = Color3.fromRGB(50, 120, 190)
	boutonV.TextColor3 = Color3.fromRGB(255, 255, 255)
	boutonV.TextSize = 12
	boutonV.Font = Enum.Font.GothamBold
	boutonV.TextWrapped = true
	boutonV.Text = "Option " .. i
	boutonV.Parent = cadreVote
	arrondir(boutonV, 8)
	boutonsVote[i] = boutonV
	boutonV.MouseButton1Click:Connect(function()
		local bon, reponse = pcall(function()
			return RemoteProgression:InvokeServer("vote", i)
		end)
		if bon and reponse then
			afficherNotification(reponse.message or "", reponse.ok)
			if reponse.ok then
				aDejaVote = true
				for j, boutonJ in ipairs(boutonsVote) do
					boutonJ.Active = false
					boutonJ.AutoButtonColor = false
					boutonJ.BackgroundColor3 = j == i and Color3.fromRGB(60, 160, 90) or Color3.fromRGB(60, 70, 85)
				end
			end
		end
	end)
end

local labelResultatVote = Instance.new("TextLabel")
labelResultatVote.Size = UDim2.new(1, -16, 0, 36)
labelResultatVote.Position = UDim2.new(0, 8, 0, 54)
labelResultatVote.BackgroundTransparency = 1
labelResultatVote.TextColor3 = Color3.fromRGB(120, 255, 170)
labelResultatVote.TextSize = 14
labelResultatVote.Font = Enum.Font.GothamBold
labelResultatVote.TextWrapped = true
labelResultatVote.Text = ""
labelResultatVote.Visible = false
labelResultatVote.Parent = cadreVote

local aDejaVote = false
RemoteInfoMonde.OnClientEvent:Connect(function(info)
	if not info then
		return
	end
	local vote = info.vote
	if vote and vote.options and vote.fin then
		local reste = vote.fin - os.clock()
		if reste > 0 then
			cadreVote.Visible = true
			if vote.resultat then
				-- resultat du vote affiche quelques secondes
				labelResultatVote.Visible = true
				labelTempsVote.Visible = false
				for _, boutonV in ipairs(boutonsVote) do
					boutonV.Visible = false
				end
				labelResultatVote.Text = "Gagnant : " .. tostring(vote.resultat)
			else
				labelResultatVote.Visible = false
				labelTempsVote.Visible = true
				labelTempsVote.Text = "Temps restant : " .. math.ceil(reste) .. " s"
				for i, boutonV in ipairs(boutonsVote) do
					boutonV.Visible = true
					boutonV.Text = vote.options[i] or ("Option " .. i)
					if not aDejaVote then
						boutonV.Active = true
						boutonV.AutoButtonColor = true
						boutonV.BackgroundColor3 = Color3.fromRGB(50, 120, 190)
					end
				end
			end
			return
		end
	end
	cadreVote.Visible = false
	aDejaVote = false
	for _, boutonV in ipairs(boutonsVote) do
		boutonV.Active = true
		boutonV.AutoButtonColor = true
		boutonV.BackgroundColor3 = Color3.fromRGB(50, 120, 190)
	end
end)
-- fin v12

-- ============================================================ v12 : nouvelles commandes du panneau Admin
boutonAdminAction("Installer le cirque", "cirque", 716, Color3.fromRGB(220, 90, 90))
boutonAdminAction("Lancer un vote de ville", "vote", 772, Color3.fromRGB(50, 120, 190))
boutonAdminAction("Objets du marche noir", "marchenoir", 828, Color3.fromRGB(150, 80, 220))

-- ============================================================ v13 : pub, champ d'energie et ponton sur la mini-carte
for _, pos in ipairs({
	Vector3.new(120, 0, -130), Vector3.new(120, 0, -95), Vector3.new(85, 0, -130),
	Vector3.new(-110, 1, 140), Vector3.new(-50, 1, 140),
}) do
	table.insert(POS_PARCELLES, pos)
	dessinerPoint(versCarte(pos.X, pos.Z), 7, Color3.fromRGB(90, 95, 110))
end

-- bouton Campagne publicitaire (+20 % de loyers pendant 3 min pour 50 000 $)
local boutonPub = creerBouton("Pub 50k", UDim2.new(1, -122, 1, -448), Color3.fromRGB(230, 120, 60))
boutonPub.MouseButton1Click:Connect(function()
	local bon, reponse = pcall(function()
		return RemoteProgression:InvokeServer("pub")
	end)
	if bon and reponse then
		afficherNotification(reponse.message or "", reponse.ok)
	end
end)
-- fin v13

-- ============================================================ v13 : nouvelles commandes du panneau Admin
boutonAdminAction("Centrales gratuites", "energie", 884, Color3.fromRGB(100, 190, 120))
boutonAdminAction("Pub gratuite (5 min)", "pub", 940, Color3.fromRGB(230, 120, 60))
boutonAdminAction("Invasion d'OVNI", "ovni", 996, Color3.fromRGB(120, 255, 180))
