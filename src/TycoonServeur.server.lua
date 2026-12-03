-- Tycoon Investisseur v2 - Logique serveur
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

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

-- ============================================================ Constantes
local NIVEAU_MAX = 5
local MULTIPLE_AMELIORATION = 1.5
local TAUX_REVENTE = 0.6
local MAX_MINUTES_LOYER = 10
local TAUX_HORS_LIGNE = 0.5
local MAX_HORS_LIGNE = 7200
local ARGENT_DEPART = 500
local BONUS_REINCARNATION = 0.25
local PRIX_REINCARNATION_BASE = 1000000
local DUREE_JOUR = 360 -- secondes reelles pour une journee de jeu
local JOURS = {"Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"}
local INTERET_DEPOT = 0.01 -- par minute
local INTERET_DETTE = 0.02 -- par minute
local IMPOT_BASE = 30 -- $ par minute et par batiment
local IMPOT_PAR_NIVEAU = 20
local PHASES_AEROPORT = 5
local PRIX_PHASE_AEROPORT = 400000
local DUREE_ENCHERE = 60
local PERIODE_ENCHERE = 300
local PERIODE_FISCALITE = 300
local PRIX_BOUTIQUE = 40000
local REVENU_BOUTIQUE = 300

-- Types 1 a 8 : ordre conserve pour la compatibilite des sauvegardes v1.
-- Types 9+ : ajouts v2 (usine, historique, hopital, ecole, caserne).
local TYPES_BATIMENTS = {
	{nom = "Maison", prix = 1000, revenu = 15, couleur = Color3.fromRGB(238, 201, 148), largeur = 10, profondeur = 10, hauteur = 6},
	{nom = "Immeuble", prix = 5000, revenu = 60, couleur = Color3.fromRGB(196, 120, 95), largeur = 12, profondeur = 12, hauteur = 14},
	{nom = "Magasin", prix = 15000, revenu = 150, couleur = Color3.fromRGB(120, 190, 210), largeur = 14, profondeur = 12, hauteur = 8},
	{nom = "Restaurant", prix = 50000, revenu = 400, couleur = Color3.fromRGB(215, 130, 60), largeur = 14, profondeur = 14, hauteur = 10},
	{nom = "Hotel", prix = 150000, revenu = 1000, couleur = Color3.fromRGB(150, 110, 200), largeur = 16, profondeur = 14, hauteur = 20, occupation = true},
	{nom = "Tour de bureaux", prix = 400000, revenu = 2500, couleur = Color3.fromRGB(130, 140, 160), largeur = 16, profondeur = 16, hauteur = 30},
	{nom = "Gratte-ciel", prix = 1000000, revenu = 6000, couleur = Color3.fromRGB(90, 160, 220), largeur = 18, profondeur = 18, hauteur = 45, phases = true},
	{nom = "Megapole", prix = 2000000, revenu = 12000, couleur = Color3.fromRGB(240, 200, 60), largeur = 20, profondeur = 20, hauteur = 60},
	{nom = "Usine", prix = 30000, revenu = 800, couleur = Color3.fromRGB(120, 125, 130), largeur = 16, profondeur = 14, hauteur = 12, usine = true},
	{nom = "Batiment historique", prix = 500000, revenu = 5000, couleur = Color3.fromRGB(205, 185, 150), largeur = 16, profondeur = 16, hauteur = 16, historique = true},
	{nom = "Hopital", prix = 120000, revenu = 1500, couleur = Color3.fromRGB(235, 240, 245), largeur = 16, profondeur = 14, hauteur = 18, service = "sante", bonusService = 0.10},
	{nom = "Ecole", prix = 60000, revenu = 700, couleur = Color3.fromRGB(220, 175, 95), largeur = 16, profondeur = 12, hauteur = 10, service = "education", bonusService = 0.05},
	{nom = "Caserne de pompiers", prix = 80000, revenu = 900, couleur = Color3.fromRGB(200, 70, 60), largeur = 16, profondeur = 12, hauteur = 12, service = "pompiers"},
}

local SPECIALES = {
	["stade"] = {nom = "Stade de football", prix = 300000, revenu = 800, couleur = Color3.fromRGB(90, 170, 90), hauteur = 20},
	["parc"] = {nom = "Parc d'attractions", prix = 250000, revenu = 1000, couleur = Color3.fromRGB(240, 130, 170), hauteur = 16},
	["port"] = {nom = "Port", prix = 150000, revenu = 1200, couleur = Color3.fromRGB(110, 130, 150), hauteur = 14},
	["aeroport"] = {nom = "Aeroport", prix = 0, revenu = 6000, couleur = Color3.fromRGB(180, 190, 205), hauteur = 24},
	["centre-commercial"] = {nom = "Centre commercial", prix = 200000, revenu = 500, couleur = Color3.fromRGB(250, 190, 90), hauteur = 12},
}

-- Configuration des 24 parcelles (4 lignes x 6 colonnes). Non listees : type par defaut.
local CONFIG_PARCELLES = {
	[4] = {type = 9},
	[5] = {type = 9},
	[9] = {speciale = "stade"},
	[10] = {speciale = "parc"},
	[13] = {type = 11},
	[14] = {type = 12},
	[15] = {type = 13},
	[16] = {type = 10},
	[17] = {type = 10},
	[18] = {speciale = "centre-commercial"},
	[19] = {speciale = "aeroport"},
	[20] = {speciale = "port"},
	[21] = {type = 10},
}

local CODES_PROMO = {
	{code = "BIENVENUE", montant = 5000},
	{code = "TYCOON2025", montant = 25000},
	{code = "INSANE50KLIKS", montant = 50000},
	{code = "MEGAPOLE", montant = 100000},
	{code = "VILLE200K", montant = 200000},
}

-- ============================================================ Etat global
local donneesJoueurs = {}
local parcelles = {}
local creerBoutiques -- declare anticipe : defini dans la suite du script

local etatMonde = {
	tempsTotal = 0,
	marche = {mult = 1, etat = "Stable"},
	inflation = 1,
	enchere = nil,
	fiscalite = nil,
	prochaineEnchere = PERIODE_ENCHERE,
	prochaineFiscalite = PERIODE_FISCALITE,
}

-- ============================================================ DataStores
local okMagasin, magasin = pcall(function()
	return DataStoreService:GetDataStore("TycoonInvestisseur_V1")
end)
if not okMagasin then
	magasin = nil
	warn("DataStore indisponible (active Studio Access to API Services pour la sauvegarde).")
end

local okClassement, magasinClassement = pcall(function()
	return DataStoreService:GetOrderedDataStore("TycoonClassement_V1")
end)
if not okClassement then
	magasinClassement = nil
end

-- ============================================================ Helpers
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

local function obtenirDonnees(joueur)
	return donneesJoueurs[joueur.UserId]
end

local function estSamedi()
	local indexJour = (math.floor(etatMonde.tempsTotal / DUREE_JOUR) + 5) % 7 + 1
	return indexJour == 6, JOURS[indexJour]
end

local function multiplicateurSoiree()
	local h = Lighting.ClockTime
	if h >= 18 and h < 23 then
		return 1.5
	end
	return 1
end

local function defParcelle(donnees)
	if donnees.speciale then
		return SPECIALES[donnees.speciale]
	end
	return TYPES_BATIMENTS[donnees.typeIndex]
end

local function possedeService(joueur, service)
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire == joueur and donnees.typeIndex then
			local t = TYPES_BATIMENTS[donnees.typeIndex]
			if t.service == service then
				return true
			end
		end
	end
	return false
end

local function usineVoisine(donnees)
	local index = donnees.index
	local voisins = {index - 1, index + 1, index - 6, index + 6}
	for _, voisin in ipairs(voisins) do
		local p = parcelles[voisin]
		if p and p.typeIndex == 9 and p.etat == "possede" then
			return true
		end
	end
	return false
end

local function multiplicateurRevenu(donnees)
	local mult = 1
	local proprietaire = donnees.proprietaire
	if proprietaire then
		local d = donneesJoueurs[proprietaire.UserId]
		if d then
			mult = mult * (1 + BONUS_REINCARNATION * (d.reincarnations or 0))
			if possedeService(proprietaire, "sante") then
				mult = mult * 1.10
			end
			if possedeService(proprietaire, "education") then
				mult = mult * 1.05
			end
		end
	end
	mult = mult * etatMonde.marche.mult
	mult = mult * multiplicateurSoiree()
	if donnees.speciale == "stade" and estSamedi() then
		mult = mult * 3
	end
	if donnees.typeIndex == 5 and donnees.occupation then
		mult = mult * donnees.occupation
	end
	if donnees.typeIndex and donnees.typeIndex ~= 9 and usineVoisine(donnees) then
		mult = mult * 0.85
	end
	return mult
end

local function revenuParcelle(donnees)
	local t = defParcelle(donnees)
	if not t then
		return 0
	end
	if donnees.speciale == "aeroport" and (donnees.phase or 0) < PHASES_AEROPORT then
		return 0
	end
	return t.revenu * MULTIPLE_AMELIORATION ^ (donnees.niveau - 1) * multiplicateurRevenu(donnees)
end

local function prixActuel(donnees)
	local t = defParcelle(donnees)
	return math.floor(t.prix * etatMonde.marche.mult * etatMonde.inflation)
end

local function coutAmelioration(donnees)
	local t = defParcelle(donnees)
	return math.floor(t.prix * 0.5 * donnees.niveau * etatMonde.inflation)
end

local function coutReincarnation(d)
	return math.floor(PRIX_REINCARNATION_BASE * (2 ^ (d.reincarnations or 0)))
end

local function revenuParMinute(joueur)
	local total = 0
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" then
			if donnees.proprietaire == joueur then
				total = total + revenuParcelle(donnees) * (donnees.coproprietaire and 0.5 or 1)
			elseif donnees.coproprietaire == joueur then
				total = total + revenuParcelle(donnees) * 0.5
			end
		end
	end
	for _, donnees in ipairs(parcelles) do
		if donnees.boutiques then
			for _, boutique in ipairs(donnees.boutiques) do
				if boutique.etat == "possede" and boutique.proprietaire == joueur then
					total = total + REVENU_BOUTIQUE * etatMonde.marche.mult
				end
			end
		end
	end
	return total
end

local function definirArgent(joueur, montant)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	d.argent = math.max(0, math.floor(montant))
	local stats = joueur:FindFirstChild("leaderstats")
	if stats then
		local argent = stats:FindFirstChild("Argent")
		if argent then
			argent.Value = d.argent
		end
	end
	RemoteMAJArgent:FireClient(joueur, d.argent, revenuParMinute(joueur))
end

local function notifier(joueur, texte, positif)
	RemoteNotification:FireClient(joueur, texte, positif)
end

-- ============================================================ Carte
local ville = Instance.new("Folder")
ville.Name = "Ville"
ville.Parent = workspace

local function creerPartie(taille, position, couleur, materiau)
	local partie = Instance.new("Part")
	partie.Anchored = true
	partie.TopSurface = Enum.SurfaceType.Smooth
	partie.BottomSurface = Enum.SurfaceType.Smooth
	partie.Size = taille
	partie.CFrame = CFrame.new(position)
	partie.Color = couleur
	partie.Material = materiau
	partie.Parent = ville
	return partie
end

creerPartie(Vector3.new(280, 2, 300), Vector3.new(0, -1, 0), Color3.fromRGB(106, 127, 63), Enum.Material.Grass)

for _, z in ipairs({-54, 0, 54}) do
	creerPartie(Vector3.new(250, 0.4, 10), Vector3.new(0, 0.2, z), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
end
for _, x in ipairs({-84, -42, 0, 42, 84}) do
	creerPartie(Vector3.new(10, 0.4, 220), Vector3.new(x, 0.2, 0), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
end
creerPartie(Vector3.new(30, 0.4, 30), Vector3.new(0, 0.2, 125), Color3.fromRGB(120, 120, 125), Enum.Material.Concrete)

-- Zone d'eau + quai pour le port (cargos animes)
local eau = creerPartie(Vector3.new(276, 1, 18), Vector3.new(0, 0.1, 139), Color3.fromRGB(60, 110, 170), Enum.Material.Glass)
eau.Transparency = 0.3
eau.Name = "Eau"
creerPartie(Vector3.new(276, 1, 4), Vector3.new(0, 0.55, 129), Color3.fromRGB(140, 120, 90), Enum.Material.WoodPlanks).Name = "Quai"

-- ============================================================ Construction des batiments
local function creerPanneau(socle, decalage)
	local panneau = Instance.new("BillboardGui")
	panneau.Name = "Panneau"
	panneau.Size = UDim2.new(0, 230, 0, 100)
	panneau.StudsOffsetWorldSpace = Vector3.new(0, decalage or 6, 0)
	panneau.MaxDistance = 70
	panneau.AlwaysOnTop = false
	panneau.Adornee = socle
	panneau.Parent = socle

	local label = Instance.new("TextLabel")
	label.Name = "Texte"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 0.25
	label.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = 14
	label.Font = Enum.Font.GothamBold
	label.TextWrapped = true
	label.Text = ""
	label.Parent = panneau

	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 8)
	coin.Parent = label
	return label
end

local function jouerConstruction(donnees, phases)
	if not donnees.batiment then
		return
	end
	local t = defParcelle(donnees)
	local hauteur = t.hauteur or 10
	local echafaudage = Instance.new("Part")
	echafaudage.Name = "Echafaudage"
	echafaudage.Anchored = true
	echafaudage.Transparency = 0.5
	echafaudage.Size = Vector3.new((t.largeur or 12) + 3, hauteur + 3, (t.profondeur or 12) + 3)
	echafaudage.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + (hauteur + 3) / 2, 0))
	echafaudage.Color = Color3.fromRGB(200, 170, 60)
	echafaudage.Material = Enum.Material.SmoothPlastic
	echafaudage.Parent = donnees.batiment

	local corps = donnees.batiment:FindFirstChild("Corps")
	if corps then
		corps.Material = Enum.Material.Concrete
	end
	task.delay(4, function()
		if echafaudage.Parent then
			echafaudage:Destroy()
		end
		if corps and corps.Parent then
			corps.Material = Enum.Material.Metal
		end
	end)
	if phases and corps then
		task.delay(8, function()
			if corps.Parent then
				corps.Material = Enum.Material.Glass
			end
		end)
	end
end

local function creerBatiment(donnees)
	if donnees.batiment then
		donnees.batiment:Destroy()
		donnees.batiment = nil
	end
	local t = defParcelle(donnees)
	local modele = Instance.new("Model")
	modele.Name = t.nom

	local hauteur = (t.hauteur or 10) * (1 + (donnees.niveau - 1) * 0.15)
	local largeur = t.largeur or 12
	local profondeur = t.profondeur or 12

	local corps = Instance.new("Part")
	corps.Name = "Corps"
	corps.Anchored = true
	corps.TopSurface = Enum.SurfaceType.Smooth
	corps.BottomSurface = Enum.SurfaceType.Smooth
	corps.Size = Vector3.new(largeur, hauteur, profondeur)
	corps.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur / 2, 0))
	corps.Color = t.couleur
	corps.Material = Enum.Material.SmoothPlastic
	corps.Parent = modele

	local bande = Instance.new("Part")
	bande.Name = "Fenetres"
	bande.Anchored = true
	bande.Size = Vector3.new(largeur + 0.2, math.max(1, hauteur * 0.08), profondeur + 0.2)
	bande.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur * 0.6, 0))
	bande.Color = Color3.fromRGB(255, 230, 150)
	bande.Material = Enum.Material.Neon
	bande.Parent = modele

	local toit = Instance.new("Part")
	toit.Name = "Toit"
	toit.Anchored = true
	toit.Size = Vector3.new(largeur + 2, 1, profondeur + 2)
	toit.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur + 0.5, 0))
	toit.Color = Color3.fromRGB(55, 55, 60)
	toit.Material = Enum.Material.Slate
	toit.Parent = modele

	if donnees.typeIndex and donnees.typeIndex >= 6 then
		local antenne = Instance.new("Part")
		antenne.Name = "Antenne"
		antenne.Anchored = true
		antenne.Size = Vector3.new(0.6, hauteur * 0.25, 0.6)
		antenne.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur + 1 + hauteur * 0.125, 0))
		antenne.Color = Color3.fromRGB(180, 60, 60)
		antenne.Material = Enum.Material.Neon
		antenne.Parent = modele
	end

	if donnees.typeIndex == 5 then
		local panneau = Instance.new("BillboardGui")
		panneau.Name = "Occupation"
		panneau.Size = UDim2.new(0, 120, 0, 30)
		panneau.StudsOffsetWorldSpace = Vector3.new(0, hauteur + 6, 0)
		panneau.Adornee = corps
		panneau.Parent = corps
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 220, 120)
		label.TextScaled = true
		label.Font = Enum.Font.GothamBold
		label.Text = "Occupation : 0%"
		label.Parent = panneau
	end

	modele.Parent = ville
	donnees.batiment = modele
end

-- ============================================================ Batiments speciaux (stade, port, parc, aeroport, centre commercial)
local function creerBatimentSpecial(donnees)
	if donnees.batiment then
		donnees.batiment:Destroy()
		donnees.batiment = nil
	end
	local t = SPECIALES[donnees.speciale]
	local modele = Instance.new("Model")
	modele.Name = t.nom
	local pos = donnees.position

	if donnees.speciale == "stade" then
		local pelouse = Instance.new("Part")
		pelouse.Anchored = true
		pelouse.Shape = Enum.PartType.Cylinder
		pelouse.Size = Vector3.new(4, 26, 26)
		pelouse.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90))
		pelouse.Color = Color3.fromRGB(80, 160, 80)
		pelouse.Material = Enum.Material.Grass
		pelouse.Parent = modele
		for angle = 0, 270, 90 do
			local projecteur = Instance.new("Part")
			projecteur.Anchored = true
			projecteur.Size = Vector3.new(1, 22, 1)
			projecteur.CFrame = CFrame.new(pos + Vector3.new(math.cos(math.rad(angle)) * 14, 12, math.sin(math.rad(angle)) * 14))
			projecteur.Color = Color3.fromRGB(220, 220, 220)
			projecteur.Parent = modele
			local lampe = Instance.new("Part")
			lampe.Anchored = true
			lampe.Size = Vector3.new(4, 2, 4)
			lampe.CFrame = CFrame.new(pos + Vector3.new(math.cos(math.rad(angle)) * 14, 23, math.sin(math.rad(angle)) * 14))
			lampe.Color = Color3.fromRGB(255, 255, 200)
			lampe.Material = Enum.Material.Neon
			lampe.Parent = modele
		end
	elseif donnees.speciale == "port" then
		local dalle = Instance.new("Part")
		dalle.Anchored = true
		dalle.Size = Vector3.new(24, 1, 18)
		dalle.CFrame = CFrame.new(pos + Vector3.new(0, 1.2, 6))
		dalle.Color = Color3.fromRGB(130, 130, 135)
		dalle.Material = Enum.Material.Concrete
		dalle.Parent = modele
		for i = 0, 3 do
			local conteneur = Instance.new("Part")
			conteneur.Anchored = true
			conteneur.Size = Vector3.new(5, 2.5, 3)
			conteneur.CFrame = CFrame.new(pos + Vector3.new(-7 + (i % 2) * 12, 3 + math.floor(i / 2) * 2.7, 2))
			conteneur.Color = Color3.fromRGB(60 + i * 40, 120, 180 - i * 30)
			conteneur.Material = Enum.Material.Metal
			conteneur.Parent = modele
		end
		local grue = Instance.new("Part")
		grue.Anchored = true
		grue.Size = Vector3.new(1.5, 20, 1.5)
		grue.CFrame = CFrame.new(pos + Vector3.new(8, 11, 8))
		grue.Color = Color3.fromRGB(220, 150, 40)
		grue.Material = Enum.Material.Metal
		grue.Parent = modele
		local fleche = Instance.new("Part")
		fleche.Anchored = true
		fleche.Size = Vector3.new(16, 1, 1)
		fleche.CFrame = CFrame.new(pos + Vector3.new(0, 21, 8))
		fleche.Color = Color3.fromRGB(220, 150, 40)
		fleche.Material = Enum.Material.Metal
		fleche.Parent = modele
	elseif donnees.speciale == "parc" then
		local arche = Instance.new("Part")
		arche.Anchored = true
		arche.Size = Vector3.new(18, 8, 1.5)
		arche.CFrame = CFrame.new(pos + Vector3.new(0, 5, -10))
		arche.Color = Color3.fromRGB(240, 100, 150)
		arche.Material = Enum.Material.Neon
		arche.Parent = modele
		local grandeRoue = Instance.new("Part")
		grandeRoue.Anchored = true
		grandeRoue.Shape = Enum.PartType.Cylinder
		grandeRoue.Size = Vector3.new(1.5, 16, 16)
		grandeRoue.CFrame = CFrame.new(pos + Vector3.new(0, 9, 4)) * CFrame.Angles(0, 0, math.rad(90))
		grandeRoue.Color = Color3.fromRGB(255, 210, 90)
		grandeRoue.Material = Enum.Material.Metal
		grandeRoue.Parent = modele
	elseif donnees.speciale == "aeroport" then
		local phase = math.max(donnees.phase or 0, 1)
		local tour = Instance.new("Part")
		tour.Anchored = true
		tour.Shape = Enum.PartType.Cylinder
		tour.Size = Vector3.new(14 + phase * 4, 4 + phase * 2, 4 + phase * 2)
		tour.CFrame = CFrame.new(pos + Vector3.new(0, (4 + phase * 2) / 2 + 1, 0)) * CFrame.Angles(0, 0, math.rad(90))
		tour.Color = t.couleur
		tour.Material = Enum.Material.SmoothPlastic
		tour.Parent = modele
		local sommet = Instance.new("Part")
		sommet.Anchored = true
		sommet.Size = Vector3.new(6, 2, 6)
		sommet.CFrame = CFrame.new(pos + Vector3.new(0, 5 + phase * 2 + 1, 0))
		sommet.Color = Color3.fromRGB(120, 200, 255)
		sommet.Material = Enum.Material.Neon
		sommet.Parent = modele
	elseif donnees.speciale == "centre-commercial" then
		local hall = Instance.new("Part")
		hall.Anchored = true
		hall.Size = Vector3.new(22, 8, 16)
		hall.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0))
		hall.Color = t.couleur
		hall.Material = Enum.Material.SmoothPlastic
		hall.Parent = modele
		local enseigne = Instance.new("Part")
		enseigne.Anchored = true
		enseigne.Size = Vector3.new(14, 2, 0.5)
		enseigne.CFrame = CFrame.new(pos + Vector3.new(0, 10, 8.2))
		enseigne.Color = Color3.fromRGB(255, 240, 150)
		enseigne.Material = Enum.Material.Neon
		enseigne.Parent = modele
	end

	modele.Parent = ville
	donnees.batiment = modele
end

-- ============================================================ Animations (coaster, avion, cargos)
local function lancerMontagnesRusses(donnees)
	if donnees.coaster then
		return
	end
	local modele = Instance.new("Model")
	modele.Name = "MontagnesRusses"
	local pos = donnees.position
	local points = {}
	for i = 0, 7 do
		local angle = math.rad(i * 45)
		local hauteur = 8 + math.sin(angle * 2) * 3
		local point = pos + Vector3.new(math.cos(angle) * 9, hauteur, math.sin(angle) * 9)
		table.insert(points, CFrame.new(point))
		local pilier = Instance.new("Part")
		pilier.Anchored = true
		pilier.Size = Vector3.new(0.8, hauteur, 0.8)
		pilier.CFrame = CFrame.new(pos + Vector3.new(math.cos(angle) * 9, hauteur / 2, math.sin(angle) * 9))
		pilier.Color = Color3.fromRGB(90, 95, 105)
		pilier.Material = Enum.Material.Metal
		pilier.Parent = modele
	end
	local wagon = Instance.new("Part")
	wagon.Anchored = true
	wagon.Size = Vector3.new(2, 1.5, 3)
	wagon.Color = Color3.fromRGB(220, 60, 60)
	wagon.Material = Enum.Material.Metal
	wagon.Parent = modele
	modele.Parent = ville
	donnees.coaster = modele

	task.spawn(function()
		local index = 1
		while wagon.Parent and modele.Parent and donnees.batiment do
			local depart = points[index]
			local arrivee = points[index % #points + 1]
			local valeur = Instance.new("CFrameValue")
			valeur.Value = depart
			valeur.Changed:Connect(function(nouvelle)
				if wagon.Parent then
					wagon.CFrame = nouvelle
				end
			end)
			local tween = TweenService:Create(valeur, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {Value = arrivee})
			tween:Play()
			tween.Completed:Wait()
			valeur:Destroy()
			index = index % #points + 1
			task.wait(0.05)
		end
	end)
end

local function lancerAvion(donnees)
	local modele = Instance.new("Model")
	local fuselage = Instance.new("Part")
	fuselage.Anchored = true
	fuselage.Size = Vector3.new(14, 2, 2)
	fuselage.Color = Color3.fromRGB(240, 240, 245)
	fuselage.Material = Enum.Material.Metal
	fuselage.Parent = modele
	local aile = Instance.new("Part")
	aile.Anchored = true
	aile.Size = Vector3.new(3, 0.5, 14)
	aile.CFrame = fuselage.CFrame * CFrame.new(-1, 0, 0)
	aile.Color = Color3.fromRGB(240, 240, 245)
	aile.Material = Enum.Material.Metal
	aile.Parent = modele
	local depart = CFrame.new(-140, 50, donnees.position.Z)
	local arrivee = CFrame.new(140, 50, donnees.position.Z)
	local valeur = Instance.new("CFrameValue")
	valeur.Value = depart
	valeur.Changed:Connect(function(nouvelle)
		if fuselage.Parent then
			modele:PivotTo(nouvelle)
		end
	end)
	modele:PivotTo(depart)
	modele.Parent = ville
	TweenService:Create(
		valeur,
		TweenInfo.new(20, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, true, 1),
		{Value = arrivee}
	):Play()
end

-- Cargos animes dans la zone d'eau (toujours actifs)
local function lancerCargos()
	for i = 1, 2 do
		local modele = Instance.new("Model")
		local coque = Instance.new("Part")
		coque.Anchored = true
		coque.Size = Vector3.new(18, 3, 6)
		coque.Color = Color3.fromRGB(70 + i * 60, 90, 120)
		coque.Material = Enum.Material.Metal
		coque.Parent = modele
		local passerelle = Instance.new("Part")
		passerelle.Anchored = true
		passerelle.Size = Vector3.new(4, 4, 5)
		passerelle.CFrame = CFrame.new(0, 3.5, 0) * CFrame.new(6, 0, 0)
		passerelle.Color = Color3.fromRGB(230, 230, 235)
		passerelle.Material = Enum.Material.Metal
		passerelle.Parent = modele
		local conteneurs = Instance.new("Part")
		conteneurs.Anchored = true
		conteneurs.Size = Vector3.new(9, 2.5, 5)
		conteneurs.CFrame = CFrame.new(0, 2.75, 0) * CFrame.new(-3, 0, 0)
		conteneurs.Color = Color3.fromRGB(200, 120 + i * 50, 60)
		conteneurs.Material = Enum.Material.Metal
		conteneurs.Parent = modele
		local z = i == 1 and 136 or 143
		local depart = CFrame.new(-135, 2, z)
		local arrivee = CFrame.new(135, 2, z)
		local valeur = Instance.new("CFrameValue")
		valeur.Value = depart
		valeur.Changed:Connect(function(nouvelle)
			if coque.Parent then
				modele:PivotTo(nouvelle)
			end
		end)
		modele:PivotTo(depart)
		modele.Parent = ville
		TweenService:Create(
			valeur,
			TweenInfo.new(30 + i * 8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, i == 1 and false or true, 0),
			{Value = arrivee}
		):Play()
	end
end

lancerCargos()

-- ============================================================ Trafic existant
local function creerVehicule(couleurCorps, tailleCorps, avecCabine)
	local modele = Instance.new("Model")
	local corps = Instance.new("Part")
	corps.Anchored = true
	corps.Size = tailleCorps
	corps.Color = couleurCorps
	corps.Material = Enum.Material.SmoothPlastic
	corps.Parent = modele
	if avecCabine then
		local cabine = Instance.new("Part")
		cabine.Anchored = true
		cabine.Size = Vector3.new(tailleCorps.X * 0.45, 0.9, tailleCorps.Z * 0.85)
		cabine.CFrame = corps.CFrame * CFrame.new(-0.2, tailleCorps.Y / 2 + 0.45, 0)
		cabine.Color = Color3.fromRGB(40, 45, 55)
		cabine.Material = Enum.Material.Glass
		cabine.Parent = modele
		local phare = Instance.new("Part")
		phare.Anchored = true
		phare.Size = Vector3.new(0.2, 0.3, tailleCorps.Z * 0.7)
		phare.CFrame = corps.CFrame * CFrame.new(tailleCorps.X / 2, 0.1, 0)
		phare.Color = Color3.fromRGB(255, 240, 180)
		phare.Material = Enum.Material.Neon
		phare.Parent = modele
	end
	modele.PrimaryPart = corps
	return modele
end

local function deplacerEnBoucle(modele, depart, arrivee, duree, allerRetour)
	local valeur = Instance.new("CFrameValue")
	valeur.Value = depart
	valeur.Changed:Connect(function(nouvelle)
		modele:PivotTo(nouvelle)
	end)
	modele:PivotTo(depart)
	local tween = TweenService:Create(
		valeur,
		TweenInfo.new(duree, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, allerRetour and true or false, 0),
		{Value = arrivee}
	)
	tween:Play()
end

task.spawn(function()
	local couleursVoitures = {
		Color3.fromRGB(220, 60, 60),
		Color3.fromRGB(60, 120, 220),
		Color3.fromRGB(240, 200, 60),
		Color3.fromRGB(90, 180, 90),
		Color3.fromRGB(240, 240, 240),
		Color3.fromRGB(60, 60, 70),
	}
	local routes = {{-54, 1}, {0, -1}, {54, 1}}
	for index, route in ipairs(routes) do
		local direction = route[2]
		local angle = math.rad(direction * 90)
		local zRoute = route[1] + direction * 2.5
		local voiture = creerVehicule(couleursVoitures[index], Vector3.new(4.5, 1.2, 2.2), true)
		voiture.Parent = ville
		deplacerEnBoucle(
			voiture,
			CFrame.new(-130, 1, zRoute) * CFrame.Angles(0, angle, 0),
			CFrame.new(130, 1, zRoute) * CFrame.Angles(0, angle, 0),
			10 + index,
			false
		)
		local voiture2 = creerVehicule(couleursVoitures[index + 3], Vector3.new(4.5, 1.2, 2.2), true)
		voiture2.Parent = ville
		deplacerEnBoucle(
			voiture2,
			CFrame.new(130, 1, zRoute - direction * 5) * CFrame.Angles(0, -angle, 0),
			CFrame.new(-130, 1, zRoute - direction * 5) * CFrame.Angles(0, -angle, 0),
			12 + index,
			false
		)
	end
	for index = 1, 6 do
		local pieton = creerVehicule(Color3.fromRGB(200, 160, 120), Vector3.new(0.8, 2, 0.8), false)
		pieton.Parent = ville
		local x = (index % 2 == 0) and 45 or -45
		deplacerEnBoucle(
			pieton,
			CFrame.new(x, 1.4, -100),
			CFrame.new(x, 1.4, 100),
			25 + index * 5,
			true
		)
	end
end)

-- ============================================================ Panneaux et etats des parcelles
local function nomProprietaires(donnees)
	local noms = {}
	if donnees.proprietaire then
		table.insert(noms, donnees.proprietaire.DisplayName)
	end
	if donnees.coproprietaire then
		table.insert(noms, donnees.coproprietaire.DisplayName .. " (co)")
	end
	return table.concat(noms, " & ")
end

local function majPanneau(donnees)
	local lignes = {}
	local t = defParcelle(donnees)
	if donnees.speciale == "aeroport" then
		if donnees.etat == "libre" then
			table.insert(lignes, "AEROPORT - Super-projet")
			table.insert(lignes, PHASES_AEROPORT .. " phases de construction")
			table.insert(lignes, "Phase : " .. formatMontant(PRIX_PHASE_AEROPORT) .. " $ chacune")
			table.insert(lignes, "E : financer la 1ere phase")
		elseif (donnees.phase or 0) < PHASES_AEROPORT then
			table.insert(lignes, "AEROPORT - En construction")
			table.insert(lignes, "Phase " .. donnees.phase .. "/" .. PHASES_AEROPORT)
			table.insert(lignes, nomProprietaires(donnees))
			table.insert(lignes, "E : financer la phase suivante (" .. formatMontant(PRIX_PHASE_AEROPORT) .. " $)")
		else
			table.insert(lignes, "AEROPORT - TERMINE !")
			table.insert(lignes, nomProprietaires(donnees))
			table.insert(lignes, "Revenu : " .. formatMontant(revenuParcelle(donnees)) .. " $/min")
		end
	elseif donnees.speciale == "centre-commercial" then
		if donnees.etat == "libre" then
			table.insert(lignes, "CENTRE COMMERCIAL")
			table.insert(lignes, "Prix : " .. formatMontant(prixActuel(donnees)) .. " $")
			table.insert(lignes, "4 boutiques louables incluses")
		else
			local vendues = 0
			for _, boutique in ipairs(donnees.boutiques or {}) do
				if boutique.etat == "possede" then
					vendues = vendues + 1
				end
			end
			table.insert(lignes, "CENTRE COMMERCIAL")
			table.insert(lignes, nomProprietaires(donnees))
			table.insert(lignes, "Loyer : " .. formatMontant(revenuParcelle(donnees)) .. " $/min")
			table.insert(lignes, "Boutiques louees : " .. vendues .. "/4 (" .. formatMontant(PRIX_BOUTIQUE) .. " $)")
		end
	elseif donnees.etat == "libre" then
		table.insert(lignes, string.upper(t.nom))
		table.insert(lignes, "Prix : " .. formatMontant(prixActuel(donnees)) .. " $")
		table.insert(lignes, "Revenu : " .. formatMontant(t.revenu) .. " $/min")
		if t.historique then
			table.insert(lignes, "Quartier historique : non renovable !")
		elseif t.usine then
			table.insert(lignes, "Zone industrielle : pollue les voisins (-15%)")
		elseif t.occupation then
			table.insert(lignes, "Revenus variables selon l'occupation")
		elseif donnees.speciale == "stade" then
			table.insert(lignes, "x3 le Samedi du cycle !")
		elseif donnees.speciale == "parc" then
			table.insert(lignes, "Avec montagnes russes animees !")
		end
	else
		table.insert(lignes, string.upper(t.nom) .. " - Niveau " .. donnees.niveau)
		table.insert(lignes, nomProprietaires(donnees))
		table.insert(lignes, "Loyer : " .. formatMontant(revenuParcelle(donnees)) .. " $/min")
		table.insert(lignes, "A collecter : " .. formatMontant(donnees.loyer) .. " $")
		if t.historique then
			table.insert(lignes, "Non renovable")
		end
	end
	donnees.labelPanneau.Text = table.concat(lignes, "\n")
end

local function appliquerEtats(donnees)
	local t = defParcelle(donnees)
	if donnees.etat == "libre" then
		donnees.promptPrincipal.ActionText = "Acheter (" .. formatMontant(prixActuel(donnees)) .. " $)"
		donnees.promptAmeliorer.Enabled = false
		donnees.promptVendre.Enabled = false
		donnees.promptCo.Enabled = false
		donnees.socle.Color = Color3.fromRGB(115, 115, 115)
	else
		donnees.promptVendre.Enabled = true
		donnees.promptCo.Enabled = true
		donnees.socle.Color = Color3.fromRGB(90, 200, 110)
		if donnees.speciale == "aeroport" then
			if (donnees.phase or 0) < PHASES_AEROPORT then
				donnees.promptPrincipal.ActionText = "Financer phase " .. (donnees.phase + 1) .. " (" .. formatMontant(PRIX_PHASE_AEROPORT) .. " $)"
			else
				donnees.promptPrincipal.ActionText = "Collecter le loyer"
			end
			donnees.promptAmeliorer.Enabled = false
		else
			donnees.promptPrincipal.ActionText = "Collecter le loyer"
			local ameliorable = not t.historique and donnees.speciale ~= "centre-commercial" and donnees.niveau < NIVEAU_MAX
			donnees.promptAmeliorer.Enabled = ameliorable
			if ameliorable then
				donnees.promptAmeliorer.ActionText = "Ameliorer (" .. formatMontant(coutAmelioration(donnees)) .. " $)"
			end
		end
		donnees.promptVendre.ActionText = "Vendre (" .. formatMontant(math.floor(donnees.investi * TAUX_REVENTE)) .. " $)"
	end
	if donnees.etat == "possede" and donnees.proprietaire then
		if donnees.coproprietaire then
			donnees.promptCo.ActionText = "Co-propriete active"
		else
			donnees.promptCo.ActionText = "Ouvrir la co-propriete (F)"
		end
	end
end

-- ============================================================ Actions joueurs
local function libererParcelle(donnees)
	donnees.etat = "libre"
	donnees.proprietaire = nil
	donnees.coproprietaire = nil
	donnees.ouvertCo = false
	donnees.niveau = 1
	donnees.investi = 0
	donnees.loyer = 0
	donnees.phase = 0
	donnees.occupation = nil
	if donnees.coaster then
		donnees.coaster:Destroy()
		donnees.coaster = nil
	end
	if donnees.batiment then
		donnees.batiment:Destroy()
		donnees.batiment = nil
	end
	if donnees.boutiques then
		for _, boutique in ipairs(donnees.boutiques) do
			boutique.etat = "libre"
			boutique.proprietaire = nil
			if boutique.batiment then
				boutique.batiment:Destroy()
				boutique.batiment = nil
			end
		end
	end
	appliquerEtats(donnees)
	majPanneau(donnees)
end

local function acheter(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		notifier(joueur, "Chargement de tes donnees... reessaie dans un instant !", false)
		return
	end
	if donnees.etat ~= "libre" then
		return
	end
	if etatMonde.enchere and etatMonde.enchere.donnees == donnees then
		notifier(joueur, "Cette parcelle est actuellement aux encheres !", false)
		return
	end
	local t = defParcelle(donnees)
	local prix = prixActuel(donnees)
	if d.argent < prix then
		notifier(joueur, "Pas assez d'argent pour " .. t.nom .. " (" .. formatMontant(prix) .. " $)", false)
		return
	end
	definirArgent(joueur, d.argent - prix)
	donnees.etat = "possede"
	donnees.proprietaire = joueur
	donnees.niveau = 1
	donnees.investi = prix
	donnees.loyer = 0
	if donnees.speciale then
		creerBatimentSpecial(donnees)
		if donnees.speciale == "centre-commercial" then
			creerBoutiques(donnees)
		end
		if donnees.speciale == "parc" then
			lancerMontagnesRusses(donnees)
		end
	else
		creerBatiment(donnees)
		jouerConstruction(donnees, TYPES_BATIMENTS[donnees.typeIndex].phases == true)
		if donnees.typeIndex == 9 then
			for _, voisin in ipairs({donnees.index - 1, donnees.index + 1, donnees.index - 6, donnees.index + 6}) do
				local p = parcelles[voisin]
				if p and p.etat == "possede" then
					majPanneau(p)
				end
			end
		end
	end
	appliquerEtats(donnees)
	majPanneau(donnees)
	notifier(joueur, "Tu as achete " .. t.nom .. " pour " .. formatMontant(prix) .. " $ !", true)
end

local function collecter(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		notifier(joueur, "Chargement de tes donnees... reessaie dans un instant !", false)
		return
	end
	if donnees.etat ~= "possede" then
		return
	end
	if donnees.proprietaire ~= joueur and donnees.coproprietaire ~= joueur then
		return
	end
	local montant = math.floor(donnees.loyer)
	if montant < 1 then
		notifier(joueur, "Le loyer n'est pas encore pret, reviens dans un instant !", false)
		return
	end
	if donnees.coproprietaire then
		local part = math.floor(montant / 2)
		donnees.loyer = donnees.loyer - part * 2
		if donnees.proprietaire == joueur then
			definirArgent(joueur, d.argent + part)
			local co = donnees.coproprietaire
			local coDonnees = obtenirDonnees(co)
			if coDonnees then
				definirArgent(co, coDonnees.argent + part)
				notifier(co, "Co-propriete : ta part de " .. formatMontant(part) .. " $ a ete collectee par " .. joueur.DisplayName, true)
			end
		else
			definirArgent(joueur, d.argent + part)
			local prop = donnees.proprietaire
			local propDonnees = obtenirDonnees(prop)
			if propDonnees then
				definirArgent(prop, propDonnees.argent + part)
				notifier(prop, "Co-propriete : ta part de " .. formatMontant(part) .. " $ collectee par " .. joueur.DisplayName, true)
			end
		end
		notifier(joueur, "+" .. formatMontant(part) .. " $ de loyer (50% co-propriete) !", true)
	else
		donnees.loyer = donnees.loyer - montant
		definirArgent(joueur, d.argent + montant)
		notifier(joueur, "+" .. formatMontant(montant) .. " $ de loyer collecte !", true)
	end
	majPanneau(donnees)
end

local function financerPhaseAeroport(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	donnees.phase = donnees.phase or 0
	if donnees.phase >= PHASES_AEROPORT then
		return
	end
	if d.argent < PRIX_PHASE_AEROPORT then
		notifier(joueur, "Il te faut " .. formatMontant(PRIX_PHASE_AEROPORT) .. " $ pour cette phase !", false)
		return
	end
	definirArgent(joueur, d.argent - PRIX_PHASE_AEROPORT)
	if donnees.etat == "libre" then
		donnees.etat = "possede"
		donnees.proprietaire = joueur
		donnees.niveau = 1
	end
	donnees.investi = donnees.investi + PRIX_PHASE_AEROPORT
	donnees.phase = donnees.phase + 1
	creerBatimentSpecial(donnees)
	appliquerEtats(donnees)
	majPanneau(donnees)
	if donnees.phase >= PHASES_AEROPORT then
		notifier(joueur, "AEROPORT TERMINE ! Tes avions rapportent desormais " .. formatMontant(revenuParcelle(donnees)) .. " $/min !", true)
		lancerAvion(donnees)
	else
		notifier(joueur, "Phase " .. donnees.phase .. "/" .. PHASES_AEROPORT .. " financee !", true)
	end
end

local function ameliorer(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		notifier(joueur, "Chargement de tes donnees... reessaie dans un instant !", false)
		return
	end
	if donnees.etat ~= "possede" or donnees.proprietaire ~= joueur then
		return
	end
	local t = defParcelle(donnees)
	if t.historique then
		notifier(joueur, "Les batiments du quartier historique ne sont pas renovables !", false)
		return
	end
	if donnees.niveau >= NIVEAU_MAX then
		notifier(joueur, "Ce batiment est deja au niveau maximum !", false)
		return
	end
	local cout = coutAmelioration(donnees)
	if d.argent < cout then
		notifier(joueur, "Il te faut " .. formatMontant(cout) .. " $ pour ameliorer !", false)
		return
	end
	definirArgent(joueur, d.argent - cout)
	donnees.niveau = donnees.niveau + 1
	donnees.investi = donnees.investi + cout
	if donnees.speciale then
		creerBatimentSpecial(donnees)
	else
		creerBatiment(donnees)
		jouerConstruction(donnees, TYPES_BATIMENTS[donnees.typeIndex].phases == true)
	end
	appliquerEtats(donnees)
	majPanneau(donnees)
	notifier(joueur, t.nom .. " ameliore au niveau " .. donnees.niveau .. " ! Revenu : " .. formatMontant(revenuParcelle(donnees)) .. " $/min", true)
end

local function vendre(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	if donnees.etat ~= "possede" or donnees.proprietaire ~= joueur then
		return
	end
	local remboursement = math.floor(donnees.investi * TAUX_REVENTE)
	definirArgent(joueur, d.argent + remboursement)
	notifier(joueur, "Tu as vendu " .. defParcelle(donnees).nom .. " pour " .. formatMontant(remboursement) .. " $.", true)
	libererParcelle(donnees)
end

local function gererCoPropriete(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d or donnees.etat ~= "possede" then
		return
	end
	if donnees.proprietaire == joueur then
		if donnees.coproprietaire then
			notifier(joueur, "Tu as deja un coproprietaire : " .. donnees.coproprietaire.DisplayName .. ".", false)
			return
		end
		donnees.ouvertCo = not donnees.ouvertCo
		if donnees.ouvertCo then
			notifier(joueur, "Parcelle ouverte a la co-propriete ! Un autre joueur peut appuyer sur E pour devenir coproprietaire (40% du prix).", true)
		else
			notifier(joueur, "Co-propriete refermee.", false)
		end
	elseif donnees.coproprietaire == joueur then
		local part = math.floor(donnees.investi * 0.4 * TAUX_REVENTE)
		definirArgent(joueur, d.argent + part)
		notifier(joueur, "Tu as vendu ta part de co-propriete pour " .. formatMontant(part) .. " $.", true)
		local prop = donnees.proprietaire
		if obtenirDonnees(prop) then
			notifier(prop, joueur.DisplayName .. " a vendu sa part de co-propriete.", false)
		end
		donnees.coproprietaire = nil
		donnees.ouvertCo = false
		appliquerEtats(donnees)
		majPanneau(donnees)
	elseif donnees.ouvertCo and not donnees.coproprietaire then
		local prix = math.floor(donnees.investi * 0.4)
		if d.argent < prix then
			notifier(joueur, "Il te faut " .. formatMontant(prix) .. " $ pour devenir coproprietaire !", false)
			return
		end
		definirArgent(joueur, d.argent - prix)
		local prop = donnees.proprietaire
		if obtenirDonnees(prop) then
			local propDonnees = obtenirDonnees(prop)
			definirArgent(prop, propDonnees.argent + prix)
			notifier(prop, joueur.DisplayName .. " est maintenant coproprietaire ! +" .. formatMontant(prix) .. " $", true)
		end
		donnees.coproprietaire = joueur
		donnees.ouvertCo = false
		appliquerEtats(donnees)
		majPanneau(donnees)
		notifier(joueur, "Tu es coproprietaire de ce batiment (50% des loyers) !", true)
	else
		notifier(joueur, "Ce batiment appartient a " .. nomProprietaires(donnees) .. ". (Le proprietaire peut ouvrir la co-propriete avec F)", false)
	end
end

-- ============================================================ Creation des 24 parcelles
local indexParcelle = 0
for ligne = 1, 4 do
	for colonne = 1, 6 do
		indexParcelle = indexParcelle + 1
		local position = Vector3.new((colonne - 3.5) * 42, 0, (ligne - 2.5) * 54)
		local config = CONFIG_PARCELLES[indexParcelle] or {}
		local typeIndex = config.type
		local speciale = config.speciale
		if not typeIndex and not speciale then
			typeIndex = ((indexParcelle - 1) % 8) + 1
		end
		local nomAffiche = speciale and SPECIALES[speciale].nom or TYPES_BATIMENTS[typeIndex].nom

		local modele = Instance.new("Model")
		modele.Name = "Parcelle" .. indexParcelle

		local socle = Instance.new("Part")
		socle.Name = "Socle"
		socle.Anchored = true
		socle.TopSurface = Enum.SurfaceType.Smooth
		socle.BottomSurface = Enum.SurfaceType.Smooth
		socle.Size = Vector3.new(28, 1, 28)
		socle.CFrame = CFrame.new(position + Vector3.new(0, 0.5, 0))
		socle.Color = Color3.fromRGB(115, 115, 115)
		socle.Material = Enum.Material.Concrete
		socle.Parent = modele

		local donnees = {
			index = indexParcelle,
			typeIndex = typeIndex,
			speciale = speciale,
			position = position,
			socle = socle,
			labelPanneau = creerPanneau(socle, speciale == "aeroport" and 12 or 6),
			etat = "libre",
			proprietaire = nil,
			coproprietaire = nil,
			ouvertCo = false,
			niveau = 1,
			investi = 0,
			loyer = 0,
			batiment = nil,
			phase = 0,
			boutiques = nil,
		}

		local function creerPrompt(nom, texte, code, active)
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = nom
			prompt.ObjectText = nomAffiche
			prompt.ActionText = texte
			prompt.KeyboardKeyCode = code
			prompt.HoldDuration = 0
			prompt.MaxActivationDistance = 14
			prompt.RequiresLineOfSight = false
			prompt.Enabled = active
			prompt.Parent = socle
			return prompt
		end

		local promptPrincipal = creerPrompt("PromptPrincipal", "Acheter", Enum.KeyCode.E, true)
		local promptAmeliorer = creerPrompt("PromptAmeliorer", "Ameliorer", Enum.KeyCode.T, false)
		local promptVendre = creerPrompt("PromptVendre", "Vendre", Enum.KeyCode.Q, false)
		local promptCo = creerPrompt("PromptCo", "Co-propriete", Enum.KeyCode.F, false)

		promptPrincipal.Triggered:Connect(function(joueur)
			if donnees.speciale == "aeroport" and (donnees.etat == "libre" or ((donnees.phase or 0) < PHASES_AEROPORT and donnees.proprietaire == joueur)) then
				financerPhaseAeroport(joueur, donnees)
			elseif donnees.speciale == "aeroport" and (donnees.phase or 0) < PHASES_AEROPORT and donnees.etat == "possede" then
				notifier(joueur, "Ce super-projet est finance par " .. nomProprietaires(donnees) .. " !", false)
			elseif donnees.etat == "libre" then
				acheter(joueur, donnees)
			elseif donnees.etat == "possede" and donnees.ouvertCo and not donnees.coproprietaire and donnees.proprietaire ~= joueur then
				gererCoPropriete(joueur, donnees)
			else
				collecter(joueur, donnees)
			end
		end)

		promptAmeliorer.Triggered:Connect(function(joueur)
			ameliorer(joueur, donnees)
		end)

		promptVendre.Triggered:Connect(function(joueur)
			vendre(joueur, donnees)
		end)

		promptCo.Triggered:Connect(function(joueur)
			gererCoPropriete(joueur, donnees)
		end)

		donnees.promptPrincipal = promptPrincipal
		donnees.promptAmeliorer = promptAmeliorer
		donnees.promptVendre = promptVendre
		donnees.promptCo = promptCo

		modele.Parent = ville
		table.insert(parcelles, donnees)
		appliquerEtats(donnees)
		majPanneau(donnees)
	end
end

-- ============================================================ Boutiques du centre commercial
-- Definition de la fonction declaree anticipee en tete de script
creerBoutiques = function(donnees)
	if donnees.boutiques then
		return
	end
	donnees.boutiques = {}
	local pos = donnees.position
	local offsets = {Vector3.new(-12, 0, -12), Vector3.new(12, 0, -12), Vector3.new(-12, 0, 12), Vector3.new(12, 0, 12)}
	for i, decalage in ipairs(offsets) do
		local pad = Instance.new("Part")
		pad.Name = "Boutique" .. i
		pad.Anchored = true
		pad.Size = Vector3.new(9, 0.6, 9)
		pad.CFrame = CFrame.new(pos + decalage + Vector3.new(0, 1.2, 0))
		pad.Color = Color3.fromRGB(200, 200, 200)
		pad.Material = Enum.Material.Concrete
		pad.Parent = donnees.batiment

		local promptAchat = Instance.new("ProximityPrompt")
		promptAchat.Name = "AcheterBoutique"
		promptAchat.ObjectText = "Boutique " .. i
		promptAchat.ActionText = "Louer (" .. formatMontant(PRIX_BOUTIQUE) .. " $)"
		promptAchat.KeyboardKeyCode = Enum.KeyCode.E
		promptAchat.HoldDuration = 0
		promptAchat.MaxActivationDistance = 10
		promptAchat.RequiresLineOfSight = false
		promptAchat.Enabled = false
		promptAchat.Parent = pad

		local promptQuitter = Instance.new("ProximityPrompt")
		promptQuitter.Name = "QuitterBoutique"
		promptQuitter.ObjectText = "Boutique " .. i
		promptQuitter.ActionText = "Resilier le bail"
		promptQuitter.KeyboardKeyCode = Enum.KeyCode.Q
		promptQuitter.HoldDuration = 0.5
		promptQuitter.MaxActivationDistance = 10
		promptQuitter.RequiresLineOfSight = false
		promptQuitter.Enabled = false
		promptQuitter.Parent = pad

		local boutique = {
			index = i,
			etat = "libre",
			proprietaire = nil,
			pad = pad,
			promptAchat = promptAchat,
			promptQuitter = promptQuitter,
			batiment = nil,
		}

		local function majBoutique()
			if boutique.etat == "libre" then
				promptAchat.Enabled = donnees.batiment ~= nil
				promptQuitter.Enabled = false
				pad.Color = Color3.fromRGB(200, 200, 200)
			else
				promptAchat.Enabled = false
				promptQuitter.Enabled = true
				pad.Color = Color3.fromRGB(100, 210, 130)
			end
		end

		promptAchat.Triggered:Connect(function(joueur)
			local d = obtenirDonnees(joueur)
			if not d then return end
			if boutique.etat ~= "libre" then return end
			if d.argent < PRIX_BOUTIQUE then
				notifier(joueur, "Il te faut " .. formatMontant(PRIX_BOUTIQUE) .. " $ pour cette boutique !", false)
				return
			end
			definirArgent(joueur, d.argent - PRIX_BOUTIQUE)
			boutique.etat = "possede"
			boutique.proprietaire = joueur
			local corpsB = Instance.new("Part")
			corpsB.Anchored = true
			corpsB.Size = Vector3.new(7, 4, 7)
			corpsB.CFrame = CFrame.new(pos + decalage + Vector3.new(0, 3.4, 0))
			corpsB.Color = Color3.fromRGB(250, 170 + i * 15, 90)
			corpsB.Material = Enum.Material.SmoothPlastic
			corpsB.Parent = donnees.batiment
			boutique.batiment = corpsB
			majBoutique()
			notifier(joueur, "Boutique louee ! Revenu : " .. formatMontant(REVENU_BOUTIQUE) .. " $/min (collecte avec le bouton Collecter tout).", true)
		end)

		promptQuitter.Triggered:Connect(function(joueur)
			if boutique.etat ~= "possede" or boutique.proprietaire ~= joueur then return end
			local d = obtenirDonnees(joueur)
			if not d then return end
			definirArgent(joueur, d.argent + math.floor(PRIX_BOUTIQUE * TAUX_REVENTE))
			boutique.etat = "libre"
			boutique.proprietaire = nil
			if boutique.batiment then
				boutique.batiment:Destroy()
				boutique.batiment = nil
			end
			majBoutique()
			notifier(joueur, "Bail resilie, boutique rendue.", false)
		end)

		table.insert(donnees.boutiques, boutique)
		majBoutique()
	end
end

-- ============================================================ Boucle economique principale
task.spawn(function()
	while true do
		task.wait(1)
		etatMonde.tempsTotal = etatMonde.tempsTotal + 1

		-- Marche immobilier dynamique (toutes les 10 s) + inflation
		if etatMonde.tempsTotal % 10 == 0 then
			local m = etatMonde.marche
			m.mult = m.mult + (math.random() - 0.5) * 0.15 + (1 - m.mult) * 0.05
			m.mult = math.clamp(m.mult, 0.6, 1.8)
			if m.mult < 0.85 then
				m.etat = "Crise"
			elseif m.mult > 1.2 then
				m.etat = "Boom"
			else
				m.etat = "Stable"
			end
			local richesse = 0
			for _, d in pairs(donneesJoueurs) do
				richesse = richesse + d.argent + (d.depot or 0)
			end
			etatMonde.inflation = 1 + math.min(1, richesse / 20000000)
		end

		-- Accumulation des loyers + occupation des hotels
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" then
				local revenuMinute = revenuParcelle(donnees)
				local maximum = revenuMinute * MAX_MINUTES_LOYER
				if donnees.loyer < maximum then
					donnees.loyer = math.min(maximum, donnees.loyer + revenuMinute / 60)
					if etatMonde.tempsTotal % 5 == 0 then
						majPanneau(donnees)
					end
				end
				if donnees.typeIndex == 5 and etatMonde.tempsTotal % 30 == 0 then
					donnees.occupation = 0.4 + math.random() * 0.6
					local corps = donnees.batiment and donnees.batiment:FindFirstChild("Corps")
					if corps then
						local panneauOcc = corps:FindFirstChild("Occupation")
						local label = panneauOcc and panneauOcc:FindFirstChild("Label")
						if label then
							label.Text = "Occupation : " .. math.floor(donnees.occupation * 100) .. "%"
						end
					end
					majPanneau(donnees)
				end
			end
			-- Loyers des boutiques (collectes via Collecter tout)
			if donnees.boutiques then
				for _, boutique in ipairs(donnees.boutiques) do
					if boutique.etat == "possede" and boutique.proprietaire then
						local maxBoutique = REVENU_BOUTIQUE * etatMonde.marche.mult * MAX_MINUTES_LOYER
						boutique.loyer = math.min(maxBoutique, (boutique.loyer or 0) + REVENU_BOUTIQUE * etatMonde.marche.mult / 60)
					end
				end
			end
		end

		-- Finances des joueurs : interets, credits, impots, assurance
		for userId, d in pairs(donneesJoueurs) do
			local joueur = Players:GetPlayerByUserId(userId)
			if joueur then
				if (d.depot or 0) > 0 then
					d.depot = d.depot + d.depot * (INTERET_DEPOT / 60)
				end
				if (d.dette or 0) > 0 then
					d.dette = d.dette + d.dette * (INTERET_DETTE / 60)
					local paiement = math.min(d.argent, math.max(5, d.dette * 0.002))
					d.argent = d.argent - paiement
					d.dette = d.dette - paiement
					if d.dette <= 1 then
						d.dette = 0
						notifier(joueur, "Credit totalement rembourse !", true)
					end
				end
				local nbBatiments = 0
				local sommeNiveaux = 0
				for _, donnees in ipairs(parcelles) do
					if donnees.etat == "possede" then
						if donnees.proprietaire == joueur then
							nbBatiments = nbBatiments + 1
							sommeNiveaux = sommeNiveaux + donnees.niveau
						elseif donnees.coproprietaire == joueur then
							nbBatiments = nbBatiments + 0.5
							sommeNiveaux = sommeNiveaux + donnees.niveau * 0.5
						end
					end
				end
				if nbBatiments > 0 then
					local impot = (IMPOT_BASE * nbBatiments + IMPOT_PAR_NIVEAU * sommeNiveaux) / 60
					d.argent = math.max(0, d.argent - impot)
				end
				if d.assurance then
					local revenu = revenuParMinute(joueur)
					if revenu <= 0 then
						d.assurance = false
						notifier(joueur, "Assurance resignee : aucun revenu a assurer.", false)
					else
						local prime = revenu * 0.01 / 60
						if d.argent >= prime then
							d.argent = d.argent - prime
						else
							d.assurance = false
							notifier(joueur, "Assurance resignee : primes impayees !", false)
						end
					end
				end
				if etatMonde.tempsTotal % 3 == 0 then
					RemoteMAJArgent:FireClient(joueur, math.floor(d.argent), revenuParMinute(joueur))
					local stats = joueur:FindFirstChild("leaderstats")
					if stats and stats:FindFirstChild("Argent") then
						stats.Argent.Value = math.floor(d.argent)
					end
				end
			end
		end

		-- Encheres : fin du compte a rebours et lancement periodique
		if etatMonde.enchere then
			if os.clock() >= etatMonde.enchere.fin then
				local enchere = etatMonde.enchere
				etatMonde.enchere = nil
				if enchere.encherisseur and obtenirDonnees(enchere.encherisseur) then
					local gagnant = enchere.encherisseur
					local donnees = enchere.donnees
					donnees.etat = "possede"
					donnees.proprietaire = gagnant
					donnees.niveau = 1
					donnees.investi = enchere.offre
					donnees.loyer = 0
					if donnees.speciale then
						creerBatimentSpecial(donnees)
						if donnees.speciale == "centre-commercial" then
							creerBoutiques(donnees)
						end
						if donnees.speciale == "parc" then
							lancerMontagnesRusses(donnees)
						end
					else
						creerBatiment(donnees)
					end
					appliquerEtats(donnees)
					majPanneau(donnees)
					notifier(gagnant, "Tu as remporte l'enchere : " .. defParcelle(donnees).nom .. " pour " .. formatMontant(enchere.offre) .. " $ !", true)
					for _, autre in ipairs(Players:GetPlayers()) do
						if autre ~= gagnant then
							notifier(autre, gagnant.DisplayName .. " a remporte l'enchere de " .. defParcelle(donnees).nom .. " !", false)
						end
					end
				end
			end
		else
			if etatMonde.tempsTotal >= etatMonde.prochaineEnchere then
				etatMonde.prochaineEnchere = etatMonde.tempsTotal + PERIODE_ENCHERE
				local libres = {}
				for _, donnees in ipairs(parcelles) do
					if donnees.etat == "libre" then
						table.insert(libres, donnees)
					end
				end
				if #libres > 0 then
					local donnees = libres[math.random(#libres)]
					etatMonde.enchere = {
						donnees = donnees,
						offre = math.max(1000, math.floor(defParcelle(donnees).prix * 0.4)),
						encherisseur = nil,
						fin = os.clock() + DUREE_ENCHERE,
					}
					for _, joueur in ipairs(Players:GetPlayers()) do
						notifier(joueur, "ENCHERE ! " .. defParcelle(donnees).nom .. " est aux encheres pendant " .. DUREE_ENCHERE .. " s !", true)
					end
				end
			end
		end

		-- Fiscalite : cycle de declaration (mini-jeu)
		if etatMonde.fiscalite and os.clock() >= etatMonde.fiscalite.expire then
			etatMonde.fiscalite = nil
		end
		if not etatMonde.fiscalite and etatMonde.tempsTotal >= etatMonde.prochaineFiscalite then
			etatMonde.prochaineFiscalite = etatMonde.tempsTotal + PERIODE_FISCALITE
			etatMonde.fiscalite = {
				options = {
					"Declaration standard (sur, petit gain)",
					"Deduction des travaux (sur, gain moyen)",
					"Optimisation agressive (gros gain, 30% de risque d'amende)",
				},
				expire = os.clock() + 90,
				repondu = {},
			}
			for _, joueur in ipairs(Players:GetPlayers()) do
				notifier(joueur, "DECLARATION FISCALE ! Ouvre le panneau Impots pour reduire tes impots (90 s) !", true)
			end
		end
	end
end)

-- Diffusion de l'etat du monde aux clients
task.spawn(function()
	while true do
		task.wait(2)
		local _, jour = estSamedi()
		local enchereInfo = nil
		if etatMonde.enchere then
			enchereInfo = {
				nom = defParcelle(etatMonde.enchere.donnees).nom,
				offre = etatMonde.enchere.offre,
				reste = math.max(0, math.floor(etatMonde.enchere.fin - os.clock())),
				moi = etatMonde.enchere.encherisseur and etatMonde.enchere.encherisseur.UserId or nil,
			}
		end
		local fiscalInfo = nil
		if etatMonde.fiscalite then
			fiscalInfo = {
				options = etatMonde.fiscalite.options,
				reste = math.max(0, math.floor(etatMonde.fiscalite.expire - os.clock())),
				repondu = {},
			}
			for userId in pairs(etatMonde.fiscalite.repondu) do
				fiscalInfo.repondu[userId] = true
			end
		end
		for _, joueur in ipairs(Players:GetPlayers()) do
			RemoteInfoMonde:FireClient(joueur, {
				jour = jour,
				marcheMult = etatMonde.marche.mult,
				marcheEtat = etatMonde.marche.etat,
				inflation = etatMonde.inflation,
				enchere = enchereInfo,
				fiscalite = fiscalInfo,
			})
		end
	end
end)

-- Evenements aleatoires : incendies (assurance + caserne protegent)
task.spawn(function()
	while true do
		task.wait(120)
		if math.random() < 0.35 then
			local possedees = {}
			for _, donnees in ipairs(parcelles) do
				if donnees.etat == "possede" and donnees.typeIndex and donnees.proprietaire then
					table.insert(possedees, donnees)
				end
			end
			if #possedees > 0 then
				local donnees = possedees[math.random(#possedees)]
				local proprietaire = donnees.proprietaire
				if possedeService(proprietaire, "pompiers") then
					notifier(proprietaire, "Un incendie a eclate (" .. defParcelle(donnees).nom .. ") : tes pompiers l'ont maitrise !", true)
				elseif obtenirDonnees(proprietaire) and obtenirDonnees(proprietaire).assurance then
					notifier(proprietaire, "Un incendie a eclate (" .. defParcelle(donnees).nom .. ") : ton assurance couvre les degats !", true)
				else
					if donnees.niveau > 1 then
						donnees.niveau = donnees.niveau - 1
						creerBatiment(donnees)
						appliquerEtats(donnees)
						majPanneau(donnees)
						notifier(proprietaire, "INCENDIE ! " .. defParcelle(donnees).nom .. " descend au niveau " .. donnees.niveau .. ". (Pense a l'assurance ou a une caserne !)", false)
					else
						libererParcelle(donnees)
						notifier(proprietaire, "INCENDIE ! Ton batiment a ete detruit... (Pense a l'assurance ou a une caserne !)", false)
					end
				end
			end
		end
	end
end)

-- ============================================================ Cycle jour/nuit
task.spawn(function()
	Lighting.ClockTime = 8
	while true do
		task.wait(2)
		Lighting.ClockTime = (Lighting.ClockTime + 24 / 180) % 24
	end
end)

-- ============================================================ Sauvegarde / chargement
local function restaurerParcelles(joueur, parcellesSauvegardees)
	for indexTexte, info in pairs(parcellesSauvegardees or {}) do
		local index = tonumber(indexTexte)
		local donnees = parcelles[index]
		if donnees and donnees.etat == "libre" then
			if donnees.speciale == "aeroport" then
				if (tonumber(info.ph) or 0) > 0 then
					donnees.etat = "possede"
					donnees.proprietaire = joueur
					donnees.phase = math.clamp(tonumber(info.ph) or 0, 0, PHASES_AEROPORT)
					donnees.investi = tonumber(info.i) or (donnees.phase * PRIX_PHASE_AEROPORT)
					creerBatimentSpecial(donnees)
					appliquerEtats(donnees)
					majPanneau(donnees)
					if donnees.phase >= PHASES_AEROPORT then
						lancerAvion(donnees)
					end
				end
			elseif donnees.speciale == "centre-commercial" then
				if (tonumber(info.ph) or 0) > 0 then
					donnees.etat = "possede"
					donnees.proprietaire = joueur
					donnees.investi = tonumber(info.i) or prixActuel(donnees)
					creerBatimentSpecial(donnees)
					creerBoutiques(donnees)
					for bIndex, bInfo in pairs(info.b or {}) do
						local boutique = donnees.boutiques[tonumber(bIndex)]
						local ancien = Players:GetPlayerByUserId(tonumber(bInfo) or 0)
						if boutique and boutique.etat == "libre" and ancien then
							boutique.etat = "possede"
							boutique.proprietaire = ancien
							boutique.promptAchat.Enabled = false
							boutique.promptQuitter.Enabled = true
							boutique.pad.Color = Color3.fromRGB(100, 210, 130)
						end
					end
					appliquerEtats(donnees)
					majPanneau(donnees)
				end
			elseif donnees.speciale then
				if tonumber(info.i) then
					donnees.etat = "possede"
					donnees.proprietaire = joueur
					donnees.investi = tonumber(info.i)
					creerBatimentSpecial(donnees)
					appliquerEtats(donnees)
					majPanneau(donnees)
					if donnees.speciale == "parc" then
						lancerMontagnesRusses(donnees)
					end
				end
			elseif info.t and TYPES_BATIMENTS[info.t] then
				donnees.etat = "possede"
				donnees.proprietaire = joueur
				donnees.typeIndex = info.t
				donnees.niveau = math.clamp(info.n or 1, 1, NIVEAU_MAX)
				donnees.investi = info.i or TYPES_BATIMENTS[info.t].prix
				donnees.loyer = 0
				creerBatiment(donnees)
				appliquerEtats(donnees)
				majPanneau(donnees)
			end
			if donnees.etat == "possede" and info.co then
				local coJoueur = Players:GetPlayerByUserId(tonumber(info.co) or 0)
				if coJoueur and coJoueur ~= joueur then
					donnees.coproprietaire = coJoueur
					appliquerEtats(donnees)
					majPanneau(donnees)
				end
			end
		end
	end
end

local function chargerJoueur(joueur)
	if donneesJoueurs[joueur.UserId] then
		return
	end
	local donnees = {argent = ARGENT_DEPART, depot = 0, dette = 0, assurance = false, codes = {}, reincarnations = 0, sauvegarde = nil}

	if magasin then
		local ok, resultat = pcall(function()
			return magasin:GetAsync("Joueur_" .. joueur.UserId)
		end)
		if ok and resultat then
			donnees.argent = resultat.argent or ARGENT_DEPART
			donnees.depot = resultat.depot or 0
			donnees.dette = resultat.dette or 0
			donnees.assurance = resultat.assurance or false
			donnees.codes = resultat.codes or {}
			donnees.reincarnations = resultat.reincarnations or 0
			donnees.sauvegarde = resultat
		end
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local valeurArgent = Instance.new("IntValue")
	valeurArgent.Name = "Argent"
	valeurArgent.Value = donnees.argent
	valeurArgent.Parent = stats
	stats.Parent = joueur

	donneesJoueurs[joueur.UserId] = donnees

	if donnees.sauvegarde then
		restaurerParcelles(joueur, donnees.sauvegarde.parcelles)
	end

	definirArgent(joueur, donnees.argent)

	if donnees.sauvegarde and donnees.sauvegarde.horodatage then
		local secondes = math.clamp(os.time() - donnees.sauvegarde.horodatage, 0, MAX_HORS_LIGNE)
		if secondes > 60 then
			local gain = math.floor(revenuParMinute(joueur) * (secondes / 60) * TAUX_HORS_LIGNE)
			if gain > 0 then
				task.delay(6, function()
					if obtenirDonnees(joueur) then
						definirArgent(joueur, obtenirDonnees(joueur).argent + gain)
						notifier(joueur, "Revenus hors ligne : +" .. formatMontant(gain) .. " $ !", true)
					end
				end)
			end
		end
	end
end

local function sauvegarder(joueur)
	local d = obtenirDonnees(joueur)
	if not d or not magasin then
		return
	end
	local parcellesSauvegardees = {}
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire == joueur then
			local info = {t = donnees.typeIndex or 0, n = donnees.niveau, i = donnees.investi}
			if donnees.speciale == "aeroport" then
				info.ph = donnees.phase
				info.t = 0
			elseif donnees.speciale == "centre-commercial" then
				info.ph = 1
				info.t = 0
				info.b = {}
				for indexB, boutique in ipairs(donnees.boutiques or {}) do
					if boutique.etat == "possede" and boutique.proprietaire then
						info.b[indexB] = boutique.proprietaire.UserId
					end
				end
			elseif donnees.speciale then
				info.t = 0
			end
			if donnees.coproprietaire then
				info.co = donnees.coproprietaire.UserId
			end
			parcellesSauvegardees[tostring(donnees.index)] = info
		end
	end
	pcall(function()
		magasin:SetAsync("Joueur_" .. joueur.UserId, {
			argent = d.argent,
			depot = math.floor(d.depot or 0),
			dette = math.floor(d.dette or 0),
			assurance = d.assurance or false,
			codes = d.codes,
			reincarnations = d.reincarnations or 0,
			parcelles = parcellesSauvegardees,
			horodatage = os.time(),
		})
	end)
	if magasinClassement then
		pcall(function()
			magasinClassement:SetAsync("Joueur_" .. joueur.UserId, d.argent)
		end)
	end
end

Players.PlayerAdded:Connect(chargerJoueur)

-- Correction v1.1.1 : charge aussi les joueurs deja presents au demarrage.
for _, joueurDejaPresent in ipairs(Players:GetPlayers()) do
	task.spawn(chargerJoueur, joueurDejaPresent)
end

Players.PlayerRemoving:Connect(function(joueur)
	sauvegarder(joueur)
	if etatMonde.enchere and etatMonde.enchere.encherisseur == joueur then
		definirArgent(joueur, obtenirDonnees(joueur).argent + etatMonde.enchere.offre)
		etatMonde.enchere = nil
		for _, autre in ipairs(Players:GetPlayers()) do
			notifier(autre, "L'enchere est annulee (l'encherisseur est parti).", false)
		end
	end
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" then
			if donnees.proprietaire == joueur then
				libererParcelle(donnees)
			elseif donnees.coproprietaire == joueur then
				donnees.coproprietaire = nil
				donnees.ouvertCo = false
				appliquerEtats(donnees)
				majPanneau(donnees)
			end
		end
		if donnees.boutiques then
			for _, boutique in ipairs(donnees.boutiques) do
				if boutique.etat == "possede" and boutique.proprietaire == joueur then
					boutique.etat = "libre"
					boutique.proprietaire = nil
					if boutique.batiment then
						boutique.batiment:Destroy()
						boutique.batiment = nil
					end
					boutique.promptAchat.Enabled = true
					boutique.promptQuitter.Enabled = false
					boutique.pad.Color = Color3.fromRGB(200, 200, 200)
				end
			end
		end
	end
	donneesJoueurs[joueur.UserId] = nil
end)

game:BindToClose(function()
	for _, joueur in ipairs(Players:GetPlayers()) do
		sauvegarder(joueur)
	end
end)

-- ============================================================ Remotes : codes, reincarnation, collecte, classement
RemoteVerifierCode.OnServerInvoke = function(joueur, codeSaisi)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	local code = string.upper(tostring(codeSaisi or ""))
	code = code:gsub("%s+", "")
	if code == "" then
		return {ok = false, message = "Entre un code !"}
	end
	for _, c in ipairs(CODES_PROMO) do
		if c.code == code then
			if table.find(d.codes, code) then
				return {ok = false, message = "Tu as deja utilise ce code !"}
			end
			table.insert(d.codes, code)
			definirArgent(joueur, d.argent + c.montant)
			return {ok = true, message = "Code valide : +" .. formatMontant(c.montant) .. " $ !"}
		end
	end
	return {ok = false, message = "Code invalide ou expire."}
end

RemoteReincarner.OnServerInvoke = function(joueur)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	local cout = coutReincarnation(d)
	if d.argent < cout then
		return {ok = false, message = "Il te faut " .. formatMontant(cout) .. " $ pour te reincarner !"}
	end
	d.reincarnations = (d.reincarnations or 0) + 1
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire == joueur then
			libererParcelle(donnees)
		end
	end
	d.depot = 0
	d.dette = 0
	d.assurance = false
	definirArgent(joueur, ARGENT_DEPART)
	return {
		ok = true,
		message = "Reincarnation " .. d.reincarnations .. " ! Tes revenus sont multiplies par " .. string.format("%.2f", 1 + BONUS_REINCARNATION * d.reincarnations) .. " !",
	}
end

local dernierCollecteTout = {}

RemoteCollecterTout.OnServerEvent:Connect(function(joueur)
	local maintenant = os.clock()
	if dernierCollecteTout[joueur.UserId] and maintenant - dernierCollecteTout[joueur.UserId] < 5 then
		return
	end
	dernierCollecteTout[joueur.UserId] = maintenant
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	local total = 0
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" then
			local part = 0
			if donnees.proprietaire == joueur then
				part = donnees.coproprietaire and 0.5 or 1
			elseif donnees.coproprietaire == joueur then
				part = 0.5
			end
			if part > 0 then
				local montant = math.floor(donnees.loyer * part)
				if montant > 0 then
					donnees.loyer = donnees.loyer - montant
					total = total + montant
					majPanneau(donnees)
				end
			end
		end
		if donnees.boutiques then
			for _, boutique in ipairs(donnees.boutiques) do
				if boutique.etat == "possede" and boutique.proprietaire == joueur then
					local montant = math.floor(boutique.loyer or 0)
					if montant > 0 then
						boutique.loyer = boutique.loyer - montant
						total = total + montant
					end
				end
			end
		end
	end
	if total > 0 then
		definirArgent(joueur, d.argent + total)
		notifier(joueur, "Collecte generale : +" .. formatMontant(total) .. " $ !", true)
	else
		notifier(joueur, "Aucun loyer a collecter pour le moment.", false)
	end
end)

local cacheClassement = {liste = nil, horodatage = 0}
local nomsCache = {}

RemoteClassement.OnServerInvoke = function()
	local maintenant = os.time()
	if cacheClassement.liste and maintenant - cacheClassement.horodatage < 30 then
		return cacheClassement.liste
	end
	if not magasinClassement then
		return {}
	end
	local ok, pages = pcall(function()
		return magasinClassement:GetSortedAsync(false, 10)
	end)
	if not ok or not pages then
		return {}
	end
	local liste = {}
	for rang, entree in ipairs(pages:GetCurrentPage()) do
		local nom = nomsCache[entree.key]
		if not nom then
			local okNom, resultat = pcall(function()
				return Players:GetNameFromUserIdAsync(tonumber(string.match(entree.key, "%d+")))
			end)
			if okNom then
				nom = resultat
				nomsCache[entree.key] = nom
			else
				nom = "Inconnu"
			end
		end
		table.insert(liste, {rang = rang, nom = nom, argent = entree.value})
	end
	cacheClassement.liste = liste
	cacheClassement.horodatage = maintenant
	return liste
end

-- ============================================================ Banque : depot, interets, credit, assurance
RemoteBanque.OnServerInvoke = function(joueur, action)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	d.depot = d.depot or 0
	d.dette = d.dette or 0

	if action == "deposer" then
		local montant = math.floor(d.argent)
		if montant <= 0 then
			return {ok = false, message = "Tu n'as plus d'argent en poche !"}
		end
		d.argent = 0
		d.depot = d.depot + montant
		definirArgent(joueur, 0)
		return {ok = true, message = "+" .. formatMontant(montant) .. " $ places a 1%/min !", depot = math.floor(d.depot), dette = math.floor(d.dette), assurance = d.assurance}
	elseif action == "retirer" then
		local montant = math.floor(d.depot)
		if montant <= 0 then
			return {ok = false, message = "Ton depot est vide !"}
		end
		d.depot = 0
		definirArgent(joueur, d.argent + montant)
		return {ok = true, message = "Depot retire : +" .. formatMontant(montant) .. " $ !", depot = 0, dette = math.floor(d.dette), assurance = d.assurance}
	elseif action == "emprunter" then
		local plafond = math.max(10000, math.floor(revenuParMinute(joueur) * 120)) - math.floor(d.dette)
		if plafond < 1000 then
			return {ok = false, message = "Ta capacite d'emprunt est epuisee (rembourse d'abord)."}
		end
		d.argent = d.argent + plafond
		d.dette = d.dette + plafond * 1.1
		definirArgent(joueur, d.argent)
		return {ok = true, message = "Credit de " .. formatMontant(plafond) .. " $ accorde ! Remboursement automatique (interets 2%/min).", depot = math.floor(d.depot), dette = math.floor(d.dette), assurance = d.assurance}
	elseif action == "rembourser" then
		if d.dette <= 0 then
			return {ok = false, message = "Tu n'as aucun credit en cours !"}
		end
		local montant = math.min(d.argent, d.dette)
		d.argent = d.argent - montant
		d.dette = d.dette - montant
		definirArgent(joueur, d.argent)
		if d.dette <= 1 then
			d.dette = 0
		end
		return {ok = true, message = "Rembourse : -" .. formatMontant(montant) .. " $ (reste " .. formatMontant(d.dette) .. " $).", depot = math.floor(d.depot), dette = math.floor(d.dette), assurance = d.assurance}
	elseif action == "assurance" then
		d.assurance = not d.assurance
		if d.assurance then
			notifier(joueur, "Assurance activee : prime de 1%/min de ton revenu. Tes batiments sont proteges des incendies !", true)
		else
			notifier(joueur, "Assurance resignee.", false)
		end
		return {ok = true, message = d.assurance and "Assurance ACTIVEE." or "Assurance DESACTIVEE.", depot = math.floor(d.depot), dette = math.floor(d.dette), assurance = d.assurance}
	end
	return {ok = false, message = "Action inconnue."}
end

-- ============================================================ Fiscalite : mini-jeu de declaration
RemoteFiscalite.OnServerInvoke = function(joueur, choix)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	local fiscal = etatMonde.fiscalite
	if not fiscal then
		return {ok = false, message = "Aucune declaration en cours."}
	end
	if fiscal.repondu[joueur.UserId] then
		return {ok = false, message = "Tu as deja declare pour ce cycle !"}
	end
	fiscal.repondu[joueur.UserId] = true
	local revenu = revenuParMinute(joueur)
	local base = math.max(500, revenu * 2)
	choix = tonumber(choix) or 1
	if choix == 1 then
		local gain = math.floor(base)
		definirArgent(joueur, d.argent + gain)
		return {ok = true, message = "Declaration standard acceptee : +" .. formatMontant(gain) .. " $ !"}
	elseif choix == 2 then
		local gain = math.floor(base * 2.5)
		definirArgent(joueur, d.argent + gain)
		return {ok = true, message = "Deduction des travaux acceptee : +" .. formatMontant(gain) .. " $ !"}
	elseif choix == 3 then
		if math.random() < 0.3 then
			local amende = math.floor(base * 4)
			d.argent = math.max(0, d.argent - amende)
			definirArgent(joueur, d.argent)
			return {ok = false, message = "CONTROLE FISCAL ! Optimisation rejetee : amende de " .. formatMontant(amende) .. " $ !"}
		end
		local gain = math.floor(base * 7)
		definirArgent(joueur, d.argent + gain)
		return {ok = true, message = "Optimisation acceptee : +" .. formatMontant(gain) .. " $ ! Bien joue."}
	end
	return {ok = false, message = "Choix invalide."}
end

-- ============================================================ Encheres de parcelles
RemoteEnchere.OnServerInvoke = function(joueur)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	local enchere = etatMonde.enchere
	if not enchere then
		return {ok = false, message = "Aucune enchere en cours."}
	end
	if enchere.encherisseur == joueur then
		return {ok = false, message = "Tu es deja la meilleure offre !"}
	end
	local offreMin = math.max(1000, math.floor(enchere.offre * 1.1))
	if d.argent < offreMin then
		return {ok = false, message = "Il te faut " .. formatMontant(offreMin) .. " $ pour surencherir !"}
	end
	definirArgent(joueur, d.argent - offreMin)
	if enchere.encherisseur and obtenirDonnees(enchere.encherisseur) then
		local ancien = obtenirDonnees(enchere.encherisseur)
		definirArgent(enchere.encherisseur, ancien.argent + enchere.offre)
		notifier(enchere.encherisseur, joueur.DisplayName .. " a surencheri ! Tes fonds sont rendus.", false)
	end
	enchere.encherisseur = joueur
	enchere.offre = offreMin
	return {ok = true, message = "Offre de " .. formatMontant(offreMin) .. " $ enregistree !", offre = offreMin}
end
