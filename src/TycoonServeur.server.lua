-- Tycoon Investisseur - Logique serveur
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local TweenService = game:GetService("TweenService")

local remotes = ReplicatedStorage:WaitForChild("TycoonRemotes")
local RemoteNotification = remotes:WaitForChild("Notification")
local RemoteMAJArgent = remotes:WaitForChild("MAJArgent")
local RemoteVerifierCode = remotes:WaitForChild("VerifierCode")
local RemoteReincarner = remotes:WaitForChild("Reincarner")
local RemoteCollecterTout = remotes:WaitForChild("CollecterTout")
local RemoteClassement = remotes:WaitForChild("Classement")

local NIVEAU_MAX = 5
local MULTIPLE_AMELIORATION = 1.5
local TAUX_REVENTE = 0.6
local MAX_MINUTES_LOYER = 10
local TAUX_HORS_LIGNE = 0.5
local MAX_HORS_LIGNE = 7200
local ARGENT_DEPART = 500
local BONUS_REINCARNATION = 0.25
local PRIX_REINCARNATION_BASE = 1000000

local TYPES_BATIMENTS = {
	{nom = "Maison", prix = 1000, revenu = 15, couleur = Color3.fromRGB(238, 201, 148), largeur = 10, profondeur = 10, hauteur = 6},
	{nom = "Immeuble", prix = 5000, revenu = 60, couleur = Color3.fromRGB(196, 120, 95), largeur = 12, profondeur = 12, hauteur = 14},
	{nom = "Magasin", prix = 15000, revenu = 150, couleur = Color3.fromRGB(120, 190, 210), largeur = 14, profondeur = 12, hauteur = 8},
	{nom = "Restaurant", prix = 50000, revenu = 400, couleur = Color3.fromRGB(215, 130, 60), largeur = 14, profondeur = 14, hauteur = 10},
	{nom = "Hotel", prix = 150000, revenu = 1000, couleur = Color3.fromRGB(150, 110, 200), largeur = 16, profondeur = 14, hauteur = 20},
	{nom = "Tour de bureaux", prix = 400000, revenu = 2500, couleur = Color3.fromRGB(130, 140, 160), largeur = 16, profondeur = 16, hauteur = 30},
	{nom = "Gratte-ciel", prix = 1000000, revenu = 6000, couleur = Color3.fromRGB(90, 160, 220), largeur = 18, profondeur = 18, hauteur = 45},
	{nom = "Megapole", prix = 2000000, revenu = 12000, couleur = Color3.fromRGB(240, 200, 60), largeur = 20, profondeur = 20, hauteur = 60},
}

local CODES_PROMO = {
	{code = "BIENVENUE", montant = 5000},
	{code = "TYCOON2025", montant = 25000},
	{code = "INSANE50KLIKS", montant = 50000},
	{code = "MEGAPOLE", montant = 100000},
}

local donneesJoueurs = {}
local parcelles = {}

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

local function revenuParcelle(donnees)
	local t = TYPES_BATIMENTS[donnees.typeIndex]
	local mult = 1
	if donnees.proprietaire then
		local d = donneesJoueurs[donnees.proprietaire.UserId]
		if d then
			mult = 1 + BONUS_REINCARNATION * (d.reincarnations or 0)
		end
	end
	return t.revenu * MULTIPLE_AMELIORATION ^ (donnees.niveau - 1) * mult
end

local function coutReincarnation(d)
	return math.floor(PRIX_REINCARNATION_BASE * (2 ^ (d.reincarnations or 0)))
end

local function coutAmelioration(donnees)
	local t = TYPES_BATIMENTS[donnees.typeIndex]
	return math.floor(t.prix * 0.5 * donnees.niveau)
end

local function obtenirDonnees(joueur)
	return donneesJoueurs[joueur.UserId]
end

local function revenuParMinute(joueur)
	local total = 0
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire == joueur then
			total = total + revenuParcelle(donnees)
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

local function creerBatiment(donnees)
	if donnees.batiment then
		donnees.batiment:Destroy()
		donnees.batiment = nil
	end
	local t = TYPES_BATIMENTS[donnees.typeIndex]
	local modele = Instance.new("Model")
	modele.Name = t.nom

	local hauteur = t.hauteur * (1 + (donnees.niveau - 1) * 0.15)

	local corps = Instance.new("Part")
	corps.Name = "Corps"
	corps.Anchored = true
	corps.TopSurface = Enum.SurfaceType.Smooth
	corps.BottomSurface = Enum.SurfaceType.Smooth
	corps.Size = Vector3.new(t.largeur, hauteur, t.profondeur)
	corps.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur / 2, 0))
	corps.Color = t.couleur
	corps.Material = Enum.Material.SmoothPlastic
	corps.Parent = modele

	local bande = Instance.new("Part")
	bande.Name = "Fenetres"
	bande.Anchored = true
	bande.Size = Vector3.new(t.largeur + 0.2, math.max(1, hauteur * 0.08), t.profondeur + 0.2)
	bande.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur * 0.6, 0))
	bande.Color = Color3.fromRGB(255, 230, 150)
	bande.Material = Enum.Material.Neon
	bande.Parent = modele

	local toit = Instance.new("Part")
	toit.Name = "Toit"
	toit.Anchored = true
	toit.Size = Vector3.new(t.largeur + 2, 1, t.profondeur + 2)
	toit.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur + 0.5, 0))
	toit.Color = Color3.fromRGB(55, 55, 60)
	toit.Material = Enum.Material.Slate
	toit.Parent = modele

	if donnees.typeIndex >= 6 then
		local antenne = Instance.new("Part")
		antenne.Name = "Antenne"
		antenne.Anchored = true
		antenne.Size = Vector3.new(0.6, hauteur * 0.25, 0.6)
		antenne.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur + 1 + hauteur * 0.125, 0))
		antenne.Color = Color3.fromRGB(180, 60, 60)
		antenne.Material = Enum.Material.Neon
		antenne.Parent = modele
	end

	modele.Parent = ville
	donnees.batiment = modele
end

local function majPanneau(donnees)
	local t = TYPES_BATIMENTS[donnees.typeIndex]
	local lignes = {}
	if donnees.etat == "libre" then
		table.insert(lignes, "PARCELLE LIBRE")
		table.insert(lignes, t.nom)
		table.insert(lignes, "Prix : " .. formatMontant(t.prix) .. " $")
		table.insert(lignes, "Revenu : " .. formatMontant(t.revenu) .. " $/min")
	else
		table.insert(lignes, string.upper(t.nom) .. " - Niveau " .. donnees.niveau)
		table.insert(lignes, "Proprietaire : " .. donnees.proprietaire.DisplayName)
		table.insert(lignes, "Loyer : " .. formatMontant(revenuParcelle(donnees)) .. " $/min")
		table.insert(lignes, "A collecter : " .. formatMontant(donnees.loyer) .. " $")
	end
	donnees.labelPanneau.Text = table.concat(lignes, "\n")
end

local function appliquerEtats(donnees)
	local t = TYPES_BATIMENTS[donnees.typeIndex]
	if donnees.etat == "libre" then
		donnees.promptPrincipal.ActionText = "Acheter (" .. formatMontant(t.prix) .. " $)"
		donnees.promptAmeliorer.Enabled = false
		donnees.promptVendre.Enabled = false
		donnees.socle.Color = Color3.fromRGB(115, 115, 115)
	else
		donnees.promptPrincipal.ActionText = "Collecter le loyer"
		donnees.promptAmeliorer.Enabled = true
		donnees.promptVendre.Enabled = true
		if donnees.niveau >= NIVEAU_MAX then
			donnees.promptAmeliorer.ActionText = "Niveau maximum"
		else
			donnees.promptAmeliorer.ActionText = "Ameliorer (" .. formatMontant(coutAmelioration(donnees)) .. " $)"
		end
		donnees.promptVendre.ActionText = "Vendre (" .. formatMontant(math.floor(donnees.investi * TAUX_REVENTE)) .. " $)"
		donnees.socle.Color = Color3.fromRGB(90, 200, 110)
	end
end

local function libererParcelle(donnees)
	donnees.etat = "libre"
	donnees.proprietaire = nil
	donnees.niveau = 1
	donnees.investi = 0
	donnees.loyer = 0
	if donnees.batiment then
		donnees.batiment:Destroy()
		donnees.batiment = nil
	end
	appliquerEtats(donnees)
	majPanneau(donnees)
end

local function acheter(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		RemoteNotification:FireClient(joueur, "Chargement de tes donnees... reessaie dans un instant !", false)
		return
	end
	if donnees.etat ~= "libre" then
		return
	end
	local t = TYPES_BATIMENTS[donnees.typeIndex]
	if d.argent < t.prix then
		RemoteNotification:FireClient(joueur, "Pas assez d'argent pour " .. t.nom .. " (" .. formatMontant(t.prix) .. " $)", false)
		return
	end
	definirArgent(joueur, d.argent - t.prix)
	donnees.etat = "possede"
	donnees.proprietaire = joueur
	donnees.niveau = 1
	donnees.investi = t.prix
	donnees.loyer = 0
	creerBatiment(donnees)
	appliquerEtats(donnees)
	majPanneau(donnees)
	RemoteNotification:FireClient(joueur, "Tu as achete " .. t.nom .. " pour " .. formatMontant(t.prix) .. " $ !", true)
end

local function collecter(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		RemoteNotification:FireClient(joueur, "Chargement de tes donnees... reessaie dans un instant !", false)
		return
	end
	if donnees.etat ~= "possede" or donnees.proprietaire ~= joueur then
		return
	end
	local montant = math.floor(donnees.loyer)
	if montant < 1 then
		RemoteNotification:FireClient(joueur, "Le loyer n'est pas encore pret, reviens dans un instant !", false)
		return
	end
	donnees.loyer = donnees.loyer - montant
	definirArgent(joueur, d.argent + montant)
	majPanneau(donnees)
	RemoteNotification:FireClient(joueur, "+" .. formatMontant(montant) .. " $ de loyer collecte !", true)
end

local function ameliorer(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		RemoteNotification:FireClient(joueur, "Chargement de tes donnees... reessaie dans un instant !", false)
		return
	end
	if donnees.etat ~= "possede" or donnees.proprietaire ~= joueur then
		return
	end
	if donnees.niveau >= NIVEAU_MAX then
		RemoteNotification:FireClient(joueur, "Ce batiment est deja au niveau maximum !", false)
		return
	end
	local cout = coutAmelioration(donnees)
	if d.argent < cout then
		RemoteNotification:FireClient(joueur, "Il te faut " .. formatMontant(cout) .. " $ pour ameliorer !", false)
		return
	end
	definirArgent(joueur, d.argent - cout)
	donnees.niveau = donnees.niveau + 1
	donnees.investi = donnees.investi + cout
	creerBatiment(donnees)
	appliquerEtats(donnees)
	majPanneau(donnees)
	RemoteNotification:FireClient(joueur, TYPES_BATIMENTS[donnees.typeIndex].nom .. " ameliore au niveau " .. donnees.niveau .. " ! Revenu : " .. formatMontant(revenuParcelle(donnees)) .. " $/min", true)
end

local function vendre(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		RemoteNotification:FireClient(joueur, "Chargement de tes donnees... reessaie dans un instant !", false)
		return
	end
	if donnees.etat ~= "possede" or donnees.proprietaire ~= joueur then
		return
	end
	local remboursement = math.floor(donnees.investi * TAUX_REVENTE)
	definirArgent(joueur, d.argent + remboursement)
	RemoteNotification:FireClient(joueur, "Tu as vendu " .. TYPES_BATIMENTS[donnees.typeIndex].nom .. " pour " .. formatMontant(remboursement) .. " $.", true)
	libererParcelle(donnees)
end

local indexParcelle = 0
for ligne = 1, 4 do
	for colonne = 1, 6 do
		indexParcelle = indexParcelle + 1
		local position = Vector3.new((colonne - 3.5) * 42, 0, (ligne - 2.5) * 54)
		local typeIndex = ((indexParcelle - 1) % #TYPES_BATIMENTS) + 1
		local t = TYPES_BATIMENTS[typeIndex]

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

		local panneau = Instance.new("BillboardGui")
		panneau.Name = "Panneau"
		panneau.Size = UDim2.new(0, 230, 0, 100)
		panneau.StudsOffsetWorldSpace = Vector3.new(0, 6, 0)
		panneau.MaxDistance = 60
		panneau.AlwaysOnTop = false
		panneau.Adornee = socle
		panneau.Parent = socle

		local labelPanneau = Instance.new("TextLabel")
		labelPanneau.Name = "Texte"
		labelPanneau.Size = UDim2.new(1, 0, 1, 0)
		labelPanneau.BackgroundTransparency = 0.25
		labelPanneau.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
		labelPanneau.TextColor3 = Color3.fromRGB(255, 255, 255)
		labelPanneau.TextSize = 14
		labelPanneau.Font = Enum.Font.GothamBold
		labelPanneau.TextWrapped = true
		labelPanneau.Text = ""
		labelPanneau.Parent = panneau

		local coinPanneau = Instance.new("UICorner")
		coinPanneau.CornerRadius = UDim.new(0, 8)
		coinPanneau.Parent = labelPanneau

		local donnees = {
			index = indexParcelle,
			typeIndex = typeIndex,
			position = position,
			socle = socle,
			labelPanneau = labelPanneau,
			etat = "libre",
			proprietaire = nil,
			niveau = 1,
			investi = 0,
			loyer = 0,
			batiment = nil,
		}

		local promptPrincipal = Instance.new("ProximityPrompt")
		promptPrincipal.Name = "PromptPrincipal"
		promptPrincipal.ObjectText = t.nom
		promptPrincipal.ActionText = "Acheter"
		promptPrincipal.KeyboardKeyCode = Enum.KeyCode.E
		promptPrincipal.HoldDuration = 0
		promptPrincipal.MaxActivationDistance = 14
		promptPrincipal.RequiresLineOfSight = false
		promptPrincipal.Parent = socle

		local promptAmeliorer = Instance.new("ProximityPrompt")
		promptAmeliorer.Name = "PromptAmeliorer"
		promptAmeliorer.ObjectText = t.nom
		promptAmeliorer.ActionText = "Ameliorer"
		promptAmeliorer.KeyboardKeyCode = Enum.KeyCode.T
		promptAmeliorer.HoldDuration = 0
		promptAmeliorer.MaxActivationDistance = 14
		promptAmeliorer.RequiresLineOfSight = false
		promptAmeliorer.Enabled = false
		promptAmeliorer.Parent = socle

		local promptVendre = Instance.new("ProximityPrompt")
		promptVendre.Name = "PromptVendre"
		promptVendre.ObjectText = t.nom
		promptVendre.ActionText = "Vendre"
		promptVendre.KeyboardKeyCode = Enum.KeyCode.Q
		promptVendre.HoldDuration = 0
		promptVendre.MaxActivationDistance = 14
		promptVendre.RequiresLineOfSight = false
		promptVendre.Enabled = false
		promptVendre.Parent = socle

		promptPrincipal.Triggered:Connect(function(joueur)
			if donnees.etat == "libre" then
				acheter(joueur, donnees)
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

		donnees.promptPrincipal = promptPrincipal
		donnees.promptAmeliorer = promptAmeliorer
		donnees.promptVendre = promptVendre

		modele.Parent = ville
		table.insert(parcelles, donnees)
		appliquerEtats(donnees)
		majPanneau(donnees)
	end
end

task.spawn(function()
	while true do
		task.wait(1)
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" then
				local revenuMinute = revenuParcelle(donnees)
				local maximum = revenuMinute * MAX_MINUTES_LOYER
				if donnees.loyer < maximum then
					donnees.loyer = math.min(maximum, donnees.loyer + revenuMinute / 60)
					majPanneau(donnees)
				end
			end
		end
	end
end)

local function restaurerParcelles(joueur, parcellesSauvegardees)
	for indexTexte, info in pairs(parcellesSauvegardees or {}) do
		local index = tonumber(indexTexte)
		local donnees = parcelles[index]
		if donnees and donnees.etat == "libre" and TYPES_BATIMENTS[info.t] then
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
	end
end

local function chargerJoueur(joueur)
	if donneesJoueurs[joueur.UserId] then
		return
	end
	local donnees = {argent = ARGENT_DEPART, codes = {}, reincarnations = 0, sauvegarde = nil}

	if magasin then
		local ok, resultat = pcall(function()
			return magasin:GetAsync("Joueur_" .. joueur.UserId)
		end)
		if ok and resultat then
			donnees.argent = resultat.argent or ARGENT_DEPART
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
						RemoteNotification:FireClient(joueur, "Revenus hors ligne : +" .. formatMontant(gain) .. " $ !", true)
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
			parcellesSauvegardees[tostring(donnees.index)] = {t = donnees.typeIndex, n = donnees.niveau, i = donnees.investi}
		end
	end
	pcall(function()
		magasin:SetAsync("Joueur_" .. joueur.UserId, {
			argent = d.argent,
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

-- Correction du bug majeur : en Studio (et parfois en ligne), le joueur peut deja
-- etre connecte AVANT que ce script ne demarre. PlayerAdded ne se declenchera
-- plus jamais pour lui : on charge aussi les joueurs deja presents.
for _, joueurDejaPresent in ipairs(Players:GetPlayers()) do
	task.spawn(chargerJoueur, joueurDejaPresent)
end

Players.PlayerRemoving:Connect(function(joueur)
	sauvegarder(joueur)
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire == joueur then
			libererParcelle(donnees)
		end
	end
	donneesJoueurs[joueur.UserId] = nil
end)

game:BindToClose(function()
	for _, joueur in ipairs(Players:GetPlayers()) do
		sauvegarder(joueur)
	end
end)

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
		if donnees.etat == "possede" and donnees.proprietaire == joueur then
			local montant = math.floor(donnees.loyer)
			if montant > 0 then
				donnees.loyer = donnees.loyer - montant
				total = total + montant
				majPanneau(donnees)
			end
		end
	end
	if total > 0 then
		definirArgent(joueur, d.argent + total)
		RemoteNotification:FireClient(joueur, "Collecte generale : +" .. formatMontant(total) .. " $ !", true)
	else
		RemoteNotification:FireClient(joueur, "Aucun loyer a collecter pour le moment.", false)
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

local function deplacerEnBoucle(modele, depart, arrivee, duree)
	local valeur = Instance.new("CFrameValue")
	valeur.Value = depart
	valeur.Changed:Connect(function(nouvelle)
		modele:PivotTo(nouvelle)
	end)
	modele:PivotTo(depart)
	local tween = TweenService:Create(
		valeur,
		TweenInfo.new(duree, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 0),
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
			10 + index
		)
		local voiture2 = creerVehicule(couleursVoitures[index + 3], Vector3.new(4.5, 1.2, 2.2), true)
		voiture2.Parent = ville
		deplacerEnBoucle(
			voiture2,
			CFrame.new(130, 1, zRoute - direction * 5) * CFrame.Angles(0, -angle, 0),
			CFrame.new(-130, 1, zRoute - direction * 5) * CFrame.Angles(0, -angle, 0),
			12 + index
		)
	end
	for index = 1, 6 do
		local pieton = creerVehicule(Color3.fromRGB(200, 160, 120), Vector3.new(0.8, 2, 0.8), false)
		pieton.Parent = ville
		local x = (index % 2 == 0) and 45 or -45
		deplacerEnBoucle(
			pieton,
			CFrame.new(x, 1.4, -100) ,
			CFrame.new(x, 1.4, 100),
			25 + index * 5
		)
	end
end)

task.spawn(function()
	local eclairage = game:GetService("Lighting")
	eclairage.ClockTime = 8
	while true do
		task.wait(2)
		eclairage.ClockTime = (eclairage.ClockTime + 24 / 180) % 24
	end
end)
