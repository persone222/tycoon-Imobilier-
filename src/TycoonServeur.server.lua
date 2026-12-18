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
local RemoteProgression = remotes:WaitForChild("Progression")
local RemotePersonnaliser = remotes:WaitForChild("Personnaliser")
local RemoteEffet = remotes:WaitForChild("Effet")
local RemoteConstruire = remotes:WaitForChild("Construire")
local RemoteBourse = remotes:WaitForChild("Bourse")
local RemoteAdmin = remotes:WaitForChild("Admin")
local BadgeService = game:GetService("BadgeService")
local TextService = game:GetService("TextService")

-- ============================================================ Constantes
local NIVEAU_MAX = 5
local MULTIPLE_AMELIORATION = 1.5
local TAUX_REVENTE = 0.6
local MAX_MINUTES_LOYER = 10
local TAUX_HORS_LIGNE = 0.5
local MAX_HORS_LIGNE = 7200
local ARGENT_DEPART = 2000 -- v5 : assez pour acheter un batiment de depart (Maison 1 000 $)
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
	-- v6 : terrain vide constructible + nouveaux batiments (indices 19 a 25)
	{nom = "Terrain vide", prix = 500, revenu = 0, couleur = Color3.fromRGB(140, 110, 75), largeur = 12, profondeur = 12, hauteur = 1, terrainVide = true},
	{nom = "Kiosque", prix = 400, revenu = 20, couleur = Color3.fromRGB(250, 160, 60), largeur = 8, profondeur = 8, hauteur = 5},
	{nom = "Station-service", prix = 120000, revenu = 1600, couleur = Color3.fromRGB(225, 225, 230), largeur = 16, profondeur = 14, hauteur = 8},
	{nom = "Pharmacie", prix = 90000, revenu = 1200, couleur = Color3.fromRGB(120, 235, 150), largeur = 14, profondeur = 12, hauteur = 9},
	{nom = "Supermarche", prix = 350000, revenu = 2400, couleur = Color3.fromRGB(90, 170, 90), largeur = 20, profondeur = 16, hauteur = 12},
	{nom = "Cinema", prix = 800000, revenu = 4500, couleur = Color3.fromRGB(75, 75, 95), largeur = 20, profondeur = 18, hauteur = 16},
	{nom = "Musee", prix = 1500000, revenu = 7000, couleur = Color3.fromRGB(225, 210, 180), largeur = 18, profondeur = 16, hauteur = 14},
	-- v7 : batiments de loisirs (indices 26 a 29)
	{nom = "Camping", prix = 15000, revenu = 600, couleur = Color3.fromRGB(120, 180, 110), largeur = 16, profondeur = 16, hauteur = 5},
	{nom = "Zoo", prix = 1800000, revenu = 8000, couleur = Color3.fromRGB(160, 200, 120), largeur = 20, profondeur = 18, hauteur = 8},
	{nom = "Aquaparc", prix = 2500000, revenu = 10000, couleur = Color3.fromRGB(90, 190, 230), largeur = 20, profondeur = 18, hauteur = 12},
	{nom = "Centre spatial", prix = 5000000, revenu = 15000, couleur = Color3.fromRGB(230, 230, 240), largeur = 20, profondeur = 20, hauteur = 18},
	-- v8 : industrie et aviation (indices 30 a 33)
	{nom = "Entrepot", prix = 40000, revenu = 1500, couleur = Color3.fromRGB(150, 140, 130), largeur = 18, profondeur = 14, hauteur = 10, production = true},
	{nom = "Hangar d'avion", prix = 600000, revenu = 5000, couleur = Color3.fromRGB(185, 190, 200), largeur = 22, profondeur = 18, hauteur = 14},
	{nom = "Tour de controle", prix = 300000, revenu = 3000, couleur = Color3.fromRGB(210, 210, 220), largeur = 12, profondeur = 12, hauteur = 22},
	{nom = "Concession de voitures", prix = 200000, revenu = 4000, couleur = Color3.fromRGB(230, 180, 60), largeur = 18, profondeur = 16, hauteur = 8},
	-- v10 : usines avancees (production plus rentable)
	{nom = "Raffinerie", prix = 1500000, revenu = 6000, couleur = Color3.fromRGB(200, 130, 60), largeur = 20, profondeur = 18, hauteur = 14},
	{nom = "Usine high-tech", prix = 3500000, revenu = 12000, couleur = Color3.fromRGB(120, 220, 240), largeur = 20, profondeur = 18, hauteur = 16},
	-- v11 : centre d'affaires (indices 36 a 39)
	{nom = "Palais des congres", prix = 6000000, revenu = 20000, couleur = Color3.fromRGB(210, 170, 240), largeur = 22, profondeur = 20, hauteur = 20},
	{nom = "Banque d'investissement", prix = 10000000, revenu = 35000, couleur = Color3.fromRGB(150, 200, 255), largeur = 22, profondeur = 20, hauteur = 28},
	{nom = "Megapole de cristal", prix = 18000000, revenu = 52000, couleur = Color3.fromRGB(180, 240, 255), largeur = 24, profondeur = 22, hauteur = 55},
	{nom = "Tour Infinity", prix = 30000000, revenu = 80000, couleur = Color3.fromRGB(255, 190, 240), largeur = 24, profondeur = 24, hauteur = 70},
	-- v13 : reseau electrique et zone balneaire (indices 40 a 43)
	{nom = "Eolienne geante", prix = 500000, revenu = 3000, couleur = Color3.fromRGB(240, 245, 250), largeur = 10, profondeur = 10, hauteur = 34},
	{nom = "Centrale solaire", prix = 1200000, revenu = 8000, couleur = Color3.fromRGB(70, 110, 190), largeur = 20, profondeur = 18, hauteur = 6},
	{nom = "Centrale nucleaire", prix = 4000000, revenu = 20000, couleur = Color3.fromRGB(200, 210, 200), largeur = 24, profondeur = 20, hauteur = 18},
	{nom = "Club de plage", prix = 900000, revenu = 5000, couleur = Color3.fromRGB(250, 215, 140), largeur = 18, profondeur = 16, hauteur = 10},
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
	-- v6 : terrains vides constructibles dans la ville de base
	[6] = {type = 19},
	[12] = {type = 19},
	[24] = {type = 19},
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

-- Declarations anticipees v3 (assignees en fin de script)
local appliquerPersonnalisation
local gagnerXP
local verifierTrophees
local tauxReventeActuel
local initialiserProgression
local declencherIncendie
local enregistrerJournal
local lancerUrgence
-- Declarations anticipees v6 (assignees en fin de script)
local creerTerrainVide
local ouvrirMenuConstruire
-- Declarations anticipees v8 (assignees en fin de script)
local creerPromptVente
local creerBoutiqueAvion
-- Declaration anticipee v7 (assignee en fin de script)
local avancerContrat
local PETS, MONTURES, TENUES, STYLES_VOITURE, TROPHEES, TITRES, PALIERS_RICHESSE

local etatMonde = {
	tempsTotal = 0,
	marche = {mult = 1, etat = "Stable"},
	inflation = 1,
	enchere = nil,
	fiscalite = nil,
	prochaineEnchere = PERIODE_ENCHERE,
	prochaineFiscalite = PERIODE_FISCALITE,
}

-- v11 : actualite economique du moment (diffusee dans le bandeau du client)
local actusDuMoment = "Bienvenue ! Investis, construis et deviens le plus grand magnat de la ville."

-- v12 : vote de la ville en cours (diffuse aux clients pour le panneau de vote)
local voteActuel = nil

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

-- v8 : statut admin (obtenu avec le code secret)
local function isAdmin(joueur)
	return joueur:GetAttribute("Admin") == true
end

-- v12 : declaration avancee (utilisee dans multiplicateurRevenu, definie plus bas)
local quartiersParIndex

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
	if etatMonde.evenement and etatMonde.evenement.type == "touristes" and os.clock() < etatMonde.evenement.expire and donnees.speciale == "stade" then
		mult = mult * 1.5 -- les touristes se ruent aussi sur le stade
	end
	if donnees.speciale == "stade" and estSamedi() then
		mult = mult * 3
	end
	if donnees.typeIndex == 5 and donnees.occupation then
		mult = mult * donnees.occupation
	end
	if donnees.typeIndex and donnees.typeIndex ~= 9 and usineVoisine(donnees) then
		mult = mult * 0.85
	end

	-- ======== v3 : evenements, progression et personnalisation
	-- Manifestation : quartier bloque
	if etatMonde.manifestation and os.clock() < etatMonde.manifestation.expire then
		if math.ceil((donnees.index or 1) / 6) == etatMonde.manifestation.ligne then
			return 0
		end
	end
	-- Vague de touristes : loyers x3
	if etatMonde.evenement and etatMonde.evenement.type == "touristes" and os.clock() < etatMonde.evenement.expire then
		mult = mult * 3
	end
	-- Celebrite : les parcelles voisines du centre gagnent +50 %
	if etatMonde.celebrite and os.clock() < etatMonde.celebrite.expire then
		local delta = math.abs((donnees.index or 0) - etatMonde.celebrite.centre)
		if delta == 1 or delta == 6 then
			mult = mult * 1.5
		end
	end
	if proprietaire then
		local d = donneesJoueurs[proprietaire.UserId]
		if d then
			-- Boost x2 achetable
			if d.boostFin and os.clock() < d.boostFin then
				mult = mult * 2
			end
			-- Pet actif
			if d.pet == "chien" then
				mult = mult * 1.05
			elseif d.pet == "hibou" then
				mult = mult * 1.12
			end
			-- Competence loyer (+10 %/point)
			local comp = d.competences or {}
			mult = mult * (1 + 0.10 * (comp.loyer or 0))
		end
	end
	-- Amenagements exterieurs
	local addons = donnees.addons or {}
	if addons.jardin then
		mult = mult * 1.08
	end
	if addons.piscine then
		mult = mult * 1.15
	end
	if addons.vip then
		mult = mult * 1.20
	end
	-- v4 : zone deserte — la valeur monte avec les investissements cumules
	if donnees.desert then
		local investiDesert = 0
		for _, p in ipairs(parcelles) do
			if p.desert and p.etat == "possede" then
				investiDesert = investiDesert + (p.investi or 0)
			end
		end
		mult = mult * (1 + math.min(1.5, investiDesert / 400000))
	end
	-- v7 : grande roue financee par la communaute, bonus global de loyer
	if etatMonde.grandeRoue and etatMonde.grandeRoue.terminee then
		mult = mult * 1.10
	end
	-- v8 : bonus de saison et evenement de saison en cours
	if etatMonde.saison then
		mult = mult * (1 + (etatMonde.saison.bonus or 0))
	end
	if etatMonde.evenementSaison and os.clock() < etatMonde.evenementSaison.expire then
		mult = mult * etatMonde.evenementSaison.mult
	end
	-- v12 : montre doree du marche noir (+5 % de loyer permanent)
	local propMult = donnees.proprietaire and donneesJoueurs[donnees.proprietaire.UserId]
	if propMult and propMult.marcheNoir and propMult.marcheNoir.montre then
		mult = mult * 1.05
	end
	-- v13 : campagnes publicitaires payantes (+20 % pendant 3 min)
	if propMult and propMult.pubFin and os.clock() < propMult.pubFin then
		mult = mult * 1.20
	end
	-- v13 : reseau electrique (+2 % de loyer par centrale possedee)
	if propMult then
		local centrales = 0
		for _, p in ipairs(parcelles) do
			if p.etat == "possede" and p.proprietaire == donnees.proprietaire
				and p.typeIndex and p.typeIndex >= 40 and p.typeIndex <= 42 then
				centrales = centrales + 1
			end
		end
		if centrales > 0 then
			mult = mult * (1 + 0.02 * centrales)
		end
	end
	-- v12 : le cirque anime le quartier (+25 % de loyer)
	if etatMonde.cirque and os.clock() < etatMonde.cirque.expire
		and quartiersParIndex(donnees.index) == etatMonde.cirque.quartier then
		mult = mult * 1.25
	end
	-- v12 : bonus gagne au vote de la ville
	if etatMonde.voteBonus and os.clock() < etatMonde.voteBonus then
		mult = mult * 2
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
	local prix = t.prix * etatMonde.marche.mult * etatMonde.inflation
	-- v4 : quartier fantome abandonne, prix casses (-60 %) pour inciter a renover
	if donnees.fantome then
		prix = prix * 0.4
	end
	return math.floor(prix)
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

-- v13.1 : grandes routes elargies avec marquages et passages pietons
for _, z in ipairs({-54, 0, 54}) do
	creerPartie(Vector3.new(276, 0.4, 12), Vector3.new(0, 0.2, z), Color3.fromRGB(66, 66, 72), Enum.Material.Asphalt)
	for x = -132, 132, 16 do
		creerPartie(Vector3.new(5, 0.12, 0.7), Vector3.new(x, 0.45, z), Color3.fromRGB(240, 235, 200), Enum.Material.SmoothPlastic)
	end
end
for _, x in ipairs({-84, -42, 0, 42, 84}) do
	creerPartie(Vector3.new(12, 0.4, 300), Vector3.new(x, 0.2, 0), Color3.fromRGB(66, 66, 72), Enum.Material.Asphalt)
	for z = -140, 140, 16 do
		creerPartie(Vector3.new(0.7, 0.12, 5), Vector3.new(x, 0.45, z), Color3.fromRGB(240, 235, 200), Enum.Material.SmoothPlastic)
	end
end
-- passages pietons blancs a chaque carrefour
for _, z in ipairs({-54, 0, 54}) do
	for _, x in ipairs({-84, -42, 0, 42, 84}) do
		for i = -2, 2 do
			creerPartie(Vector3.new(0.8, 0.12, 8), Vector3.new(x + i * 1.8, 0.46, z), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic)
		end
	end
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

-- ============================================================ v5 : vraie forme des batiments
-- v8 : district d'une parcelle (pour la decoration signature et la bourse)
quartiersParIndex = function(index)
	if not index then
		return nil
	end
	if index <= 6 then
		return "Populaire"
	elseif index <= 12 then
		return "Affaires"
	elseif index <= 18 then
		return "Premium"
	elseif index <= 24 then
		return "Gratte-ciel"
	elseif index >= 38 and index <= 40 then
		return "Culturel"
	elseif index >= 41 and index <= 43 then
		return "Commerce"
	elseif index >= 44 and index <= 46 then
		return "Village"
	elseif index >= 47 and index <= 52 then
		return "Loisirs"
	elseif index >= 53 and index <= 58 then
		return "Industriel"
	elseif index >= 59 and index <= 64 then
		return "Aeroport"
	end
	return nil
end

local function decorerBatiment(donnees, modele, t, pos, hauteur, largeur, profondeur)
	local typeI = donnees.typeIndex
	if not typeI then
		return
	end
	local function partie(nom, taille, cframe, couleur, materiau)
		local p = Instance.new("Part")
		p.Name = nom
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Size = taille
		p.CFrame = cframe
		p.Color = couleur
		p.Material = materiau or Enum.Material.SmoothPlastic
		p.Parent = modele
		return p
	end
	local function wedge(nom, taille, cframe, couleur, materiau)
		local p = Instance.new("WedgePart")
		p.Name = nom
		p.Anchored = true
		p.Size = taille
		p.CFrame = cframe
		p.Color = couleur
		p.Material = materiau or Enum.Material.Slate
		p.Parent = modele
		return p
	end
	local base = pos + Vector3.new(0, 1, 0) -- dessus du socle
	local facade = base + Vector3.new(0, 0, profondeur / 2) -- cote avant
	local fenetre = Color3.fromRGB(255, 230, 150)

	if typeI == 1 then
		-- Maison : toit a deux pentes, porte et fenetres
		local demi = (largeur + 2) / 2
		wedge("PenteGauche", Vector3.new(demi, math.max(2, hauteur * 0.3), profondeur + 2),
			CFrame.new(base + Vector3.new(-demi / 2, hauteur + math.max(1, hauteur * 0.15), 0)), Color3.fromRGB(150, 60, 50))
		wedge("PenteDroite", Vector3.new(demi, math.max(2, hauteur * 0.3), profondeur + 2),
			CFrame.new(base + Vector3.new(demi / 2, hauteur + math.max(1, hauteur * 0.15), 0)) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(150, 60, 50))
		partie("Porte", Vector3.new(2, 3.5, 0.4), CFrame.new(facade + Vector3.new(0, 1.75, 0.15)), Color3.fromRGB(90, 60, 40), Enum.Material.Wood)
		partie("FenetreG", Vector3.new(2, 2, 0.3), CFrame.new(facade + Vector3.new(-largeur / 3, 3.5, 0.1)), fenetre, Enum.Material.Glass)
		partie("FenetreD", Vector3.new(2, 2, 0.3), CFrame.new(facade + Vector3.new(largeur / 3, 3.5, 0.1)), fenetre, Enum.Material.Glass)
	elseif typeI == 2 then
		-- Immeuble : balcons + porte
		partie("Porte", Vector3.new(2.4, 3.6, 0.4), CFrame.new(facade + Vector3.new(0, 1.8, 0.15)), Color3.fromRGB(70, 70, 80), Enum.Material.Metal)
		for etage = 1, 2 do
			partie("Balcon" .. etage, Vector3.new(largeur * 0.6, 0.3, 2.4), CFrame.new(facade + Vector3.new(0, hauteur * 0.3 * etage, 1.2)), Color3.fromRGB(120, 120, 130), Enum.Material.Metal)
			partie("GardeCorps" .. etage, Vector3.new(largeur * 0.6, 0.9, 0.2), CFrame.new(facade + Vector3.new(0, hauteur * 0.3 * etage + 0.6, 2.3)), fenetre, Enum.Material.Glass)
		end
	elseif typeI == 3 then
		-- Magasin : vitrine, auvent et enseigne neon
		partie("Vitrine", Vector3.new(largeur * 0.7, 3.5, 0.3), CFrame.new(facade + Vector3.new(0, 2.2, 0.1)), fenetre, Enum.Material.Glass)
		partie("Auvent", Vector3.new(largeur * 0.8, 0.3, 3), CFrame.new(facade + Vector3.new(0, 4.6, 1.5)), Color3.fromRGB(220, 70, 90))
		partie("Enseigne", Vector3.new(largeur * 0.7, 1, 0.3), CFrame.new(facade + Vector3.new(0, 5.6, 0.1)), Color3.fromRGB(120, 255, 180), Enum.Material.Neon)
	elseif typeI == 4 then
		-- Restaurant : terrasse avec tables et parasols, enseigne rouge
		partie("Enseigne", Vector3.new(largeur * 0.6, 1, 0.3), CFrame.new(facade + Vector3.new(0, 5, 0.1)), Color3.fromRGB(255, 90, 90), Enum.Material.Neon)
		for i = -1, 1, 2 do
			partie("PiedParasol", Vector3.new(0.3, 4, 0.3), CFrame.new(base + Vector3.new(i * 6, 2, profondeur / 2 + 4)), Color3.fromRGB(120, 120, 120), Enum.Material.Metal)
			partie("Parasol", Vector3.new(4, 0.6, 4), CFrame.new(base + Vector3.new(i * 6, 4.2, profondeur / 2 + 4)), Color3.fromRGB(240, 120, 120))
			partie("Table", Vector3.new(2.2, 1, 2.2), CFrame.new(base + Vector3.new(i * 6, 0.5, profondeur / 2 + 4)), Color3.fromRGB(200, 170, 130), Enum.Material.Wood)
		end
	elseif typeI == 5 then
		-- Hotel : marquise a l'entree + deux drapeaux
		partie("Marquise", Vector3.new(largeur * 0.5, 0.4, 4), CFrame.new(facade + Vector3.new(0, 4.2, 2)), Color3.fromRGB(140, 60, 200), Enum.Material.Fabric)
		partie("Porte", Vector3.new(3, 4, 0.4), CFrame.new(facade + Vector3.new(0, 2, 0.15)), Color3.fromRGB(80, 50, 110), Enum.Material.Wood)
		for i = -1, 1, 2 do
			partie("MastDrapeau", Vector3.new(0.25, 8, 0.25), CFrame.new(base + Vector3.new(i * (largeur / 2 - 1), hauteur + 4, -profondeur / 2 + 1)), Color3.fromRGB(180, 180, 190), Enum.Material.Metal)
			partie("Drapeau", Vector3.new(0.2, 1.6, 2.6), CFrame.new(base + Vector3.new(i * (largeur / 2 - 1), hauteur + 7, -profondeur / 2 + 2.4)), Color3.fromRGB(150, 110, 200))
		end
	elseif typeI == 6 or typeI == 7 then
		-- Tour de bureaux / gratte-ciel : etage en retrait + bandes neon + fleche
		partie("Retrait", Vector3.new(largeur * 0.6, hauteur * 0.18, profondeur * 0.6), CFrame.new(base + Vector3.new(0, hauteur + hauteur * 0.09, 0)), t.couleur)
		for i = -1, 1, 2 do
			partie("BandeNeon" .. i, Vector3.new(0.4, hauteur * 0.85, 0.4), CFrame.new(base + Vector3.new(i * largeur * 0.28, hauteur / 2, profondeur / 2 + 0.2)), fenetre, Enum.Material.Neon)
		end
		partie("Fleche", Vector3.new(0.4, hauteur * 0.35, 0.4), CFrame.new(base + Vector3.new(0, hauteur + hauteur * 0.18 + hauteur * 0.175, 0)), Color3.fromRGB(230, 230, 240), Enum.Material.Metal)
	elseif typeI == 8 then
		-- Megapole : deux tours jumelles + passerelle
		for i = -1, 1, 2 do
			partie("TourJumelle" .. i, Vector3.new(largeur * 0.35, hauteur * 0.75, profondeur), CFrame.new(base + Vector3.new(i * largeur * 0.35, hauteur * 0.375, 0)), t.couleur)
			partie("Sommet" .. i, Vector3.new(0.3, hauteur * 0.3, 0.3), CFrame.new(base + Vector3.new(i * largeur * 0.35, hauteur * 0.75 + hauteur * 0.15, 0)), Color3.fromRGB(255, 240, 180), Enum.Material.Neon)
		end
		partie("Passerelle", Vector3.new(largeur * 0.35, 0.6, 2), CFrame.new(base + Vector3.new(0, hauteur * 0.6, 0)), fenetre, Enum.Material.Glass)
	elseif typeI == 9 then
		-- Usine : cheminee et reservoir
		partie("Cheminee", Vector3.new(2.2, hauteur * 1.1, 2.2), CFrame.new(base + Vector3.new(-largeur / 3, hauteur + hauteur * 0.3, -profondeur / 3)), Color3.fromRGB(140, 60, 50), Enum.Material.Brick)
		partie("Reservoir", Vector3.new(6, 6, 6), CFrame.new(base + Vector3.new(largeur / 3, 3, -profondeur / 3)), Color3.fromRGB(170, 175, 185))
		partie("Fumee", Vector3.new(1.2, 1.2, 1.2), CFrame.new(base + Vector3.new(-largeur / 3, hauteur + hauteur * 0.3 + 6, -profondeur / 3)), Color3.fromRGB(200, 200, 205), Enum.Material.Neon)
	elseif typeI == 10 then
		-- Batiment historique : dome et colonnes
		partie("Dome", Vector3.new(largeur * 0.6, largeur * 0.6, largeur * 0.6), CFrame.new(base + Vector3.new(0, hauteur + largeur * 0.25, 0)), Color3.fromRGB(120, 170, 200))
		for i = -1.5, 1.5 do
			partie("Colonne" .. i, Vector3.new(1.2, hauteur * 0.7, 1.2), CFrame.new(base + Vector3.new(i * largeur / 4, hauteur * 0.35, profondeur / 2 + 0.8)), Color3.fromRGB(230, 225, 210), Enum.Material.Marble)
		end
	elseif typeI == 11 then
		-- Hopital : croix rouge neon sur la facade
		partie("CroixH", Vector3.new(4, 1.2, 0.4), CFrame.new(facade + Vector3.new(0, hauteur - 2, 0.15)), Color3.fromRGB(255, 60, 60), Enum.Material.Neon)
		partie("CroixV", Vector3.new(1.2, 4, 0.4), CFrame.new(facade + Vector3.new(0, hauteur - 2, 0.15)), Color3.fromRGB(255, 60, 60), Enum.Material.Neon)
		partie("Entree", Vector3.new(4, 3.5, 1), CFrame.new(facade + Vector3.new(0, 1.75, 0.5)), Color3.fromRGB(200, 220, 235), Enum.Material.Glass)
	elseif typeI == 12 then
		-- Ecole : preau et drapeau
		partie("Preau", Vector3.new(largeur * 0.5, 0.4, 5), CFrame.new(facade + Vector3.new(0, 4, 2.5)), Color3.fromRGB(190, 150, 80))
		partie("PoteauPreau", Vector3.new(0.3, 4, 0.3), CFrame.new(facade + Vector3.new(largeur * 0.2, 2, 4.5)), Color3.fromRGB(120, 120, 125), Enum.Material.Metal)
		partie("PoteauPreau2", Vector3.new(0.3, 4, 0.3), CFrame.new(facade + Vector3.new(-largeur * 0.2, 2, 4.5)), Color3.fromRGB(120, 120, 125), Enum.Material.Metal)
		partie("MastEcole", Vector3.new(0.25, 9, 0.25), CFrame.new(base + Vector3.new(largeur / 2 - 1, 4.5, -profondeur / 2 + 1)), Color3.fromRGB(180, 180, 190), Enum.Material.Metal)
		partie("DrapeauEcole", Vector3.new(0.2, 1.4, 2.4), CFrame.new(base + Vector3.new(largeur / 2 - 1, 8, -profondeur / 2 + 2.2)), Color3.fromRGB(220, 175, 95))
	elseif typeI == 13 then
		-- Caserne : porte de garage + echelle laterale
		partie("PorteGarage", Vector3.new(largeur * 0.5, 4.5, 0.5), CFrame.new(facade + Vector3.new(0, 2.25, 0.2)), Color3.fromRGB(220, 90, 70), Enum.Material.Metal)
		partie("RailEchelle", Vector3.new(0.3, hauteur, 0.3), CFrame.new(base + Vector3.new(largeur / 2 + 0.4, hauteur / 2, 0)), Color3.fromRGB(200, 80, 60), Enum.Material.Metal)
		partie("RailEchelle2", Vector3.new(0.3, hauteur, 0.3), CFrame.new(base + Vector3.new(largeur / 2 + 1.4, hauteur / 2, 0)), Color3.fromRGB(200, 80, 60), Enum.Material.Metal)
	elseif typeI == 18 then
		-- Terrain vague : pierres et buisson
		partie("Pierre1", Vector3.new(2.5, 1.5, 2), CFrame.new(base + Vector3.new(-6, 0.75, 5)) * CFrame.Angles(0, 0.4, 0), Color3.fromRGB(150, 145, 135), Enum.Material.Slate)
		partie("Pierre2", Vector3.new(1.8, 1, 1.6), CFrame.new(base + Vector3.new(7, 0.5, -4)) * CFrame.Angles(0, 1.2, 0), Color3.fromRGB(150, 145, 135), Enum.Material.Slate)
		partie("Buisson", Vector3.new(3, 1.6, 3), CFrame.new(base + Vector3.new(2, 0.8, 8)), Color3.fromRGB(110, 150, 80), Enum.Material.Grass)
	elseif typeI == 20 then
		-- v6 Kiosque : comptoir, auvent raye et enseigne
		partie("Comptoir", Vector3.new(largeur * 0.8, 1.2, 1.2), CFrame.new(facade + Vector3.new(0, 1.2, 1)), Color3.fromRGB(200, 150, 100), Enum.Material.Wood)
		partie("AuventKiosque", Vector3.new(largeur + 2, 0.4, 3.4), CFrame.new(base + Vector3.new(0, hauteur + 0.6, 1.4)), Color3.fromRGB(235, 85, 85), Enum.Material.Fabric)
		partie("AuventKiosque2", Vector3.new(largeur + 2, 0.4, 1.6), CFrame.new(base + Vector3.new(0, hauteur + 1, 3.4)), Color3.fromRGB(250, 250, 245), Enum.Material.Fabric)
		partie("EnseigneKiosque", Vector3.new(largeur * 0.6, 0.9, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 1, 0.15)), Color3.fromRGB(255, 200, 90), Enum.Material.Neon)
	elseif typeI == 21 then
		-- v6 Station-service : auvent sur piliers + deux pompes
		partie("AuventStation", Vector3.new(largeur * 1.1, 0.8, profondeur * 0.7), CFrame.new(base + Vector3.new(0, 5.5, -1)), Color3.fromRGB(235, 60, 60))
		for dx = -1, 1, 2 do
			partie("PilierStation", Vector3.new(1, 5.5, 1), CFrame.new(base + Vector3.new(dx * largeur * 0.35, 2.75, -1)), Color3.fromRGB(160, 160, 170), Enum.Material.Metal)
		end
		for dx = -1, 1, 2 do
			partie("Pompe" .. dx, Vector3.new(1.4, 3, 1), CFrame.new(base + Vector3.new(dx * 3.5, 1.5, -1)), Color3.fromRGB(230, 90, 60), Enum.Material.Metal)
			partie("EcranPompe", Vector3.new(0.8, 1, 0.2), CFrame.new(base + Vector3.new(dx * 3.5, 2, -0.4)), fenetre, Enum.Material.Glass)
		end
		partie("BandeStation", Vector3.new(largeur * 0.7, 1.2, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 2, 0.15)), Color3.fromRGB(235, 60, 60), Enum.Material.Neon)
	elseif typeI == 22 then
		-- v6 Pharmacie : croix verte neon + vitrine
		partie("CroixPhH", Vector3.new(3.2, 1, 0.4), CFrame.new(facade + Vector3.new(0, hauteur - 1.6, 0.15)), Color3.fromRGB(60, 230, 120), Enum.Material.Neon)
		partie("CroixPhV", Vector3.new(1, 3.2, 0.4), CFrame.new(facade + Vector3.new(0, hauteur - 1.6, 0.15)), Color3.fromRGB(60, 230, 120), Enum.Material.Neon)
		partie("VitrinePh", Vector3.new(largeur * 0.65, 3, 0.3), CFrame.new(facade + Vector3.new(0, 2, 0.1)), fenetre, Enum.Material.Glass)
		partie("AuventPh", Vector3.new(largeur * 0.75, 0.3, 2.4), CFrame.new(facade + Vector3.new(0, 4, 1.2)), Color3.fromRGB(90, 200, 130))
	elseif typeI == 23 then
		-- v6 Supermarche : grande facade vitree, panneaux du toit et caddies
		partie("FacadeSuper", Vector3.new(largeur * 0.85, hauteur * 0.5, 0.3), CFrame.new(facade + Vector3.new(0, hauteur * 0.3, 0.15)), fenetre, Enum.Material.Glass)
		partie("BandeauSuper", Vector3.new(largeur * 0.85, 1.6, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 1.4, 0.15)), Color3.fromRGB(120, 255, 140), Enum.Material.Neon)
		for dx = -1, 1 do
			partie("PanoduToit" .. dx, Vector3.new(4, 3, 0.4), CFrame.new(base + Vector3.new(dx * 5, hauteur + 1.5, 0)), Color3.fromRGB(220, 235, 245), Enum.Material.Metal)
		end
		for dx = -1, 1, 2 do
			partie("Caddie" .. dx, Vector3.new(1.2, 1.4, 1), CFrame.new(base + Vector3.new(dx * (largeur / 2 + 1.5), 0.7, profondeur / 2 + 1)), Color3.fromRGB(190, 195, 205), Enum.Material.Metal)
		end
	elseif typeI == 24 then
		-- v6 Cinema : marquise lumineuse, affiches et grand ecran sur le toit
		partie("MarquiseCine", Vector3.new(largeur * 0.9, 1.2, 4), CFrame.new(facade + Vector3.new(0, 5.5, 2)), Color3.fromRGB(255, 90, 160), Enum.Material.Neon)
		for dx = -1, 1 do
			partie("Affiche" .. dx, Vector3.new(3, 4.5, 0.3), CFrame.new(facade + Vector3.new(dx * 6, 3, 0.3)), Color3.fromRGB(90, 180, 255), Enum.Material.Glass)
		end
		partie("EcranCine", Vector3.new(largeur * 0.7, hauteur * 0.4, 0.5), CFrame.new(base + Vector3.new(0, hauteur + hauteur * 0.2, 0)), Color3.fromRGB(120, 220, 255), Enum.Material.Neon)
		partie("PorteCine", Vector3.new(3.4, 4, 0.4), CFrame.new(facade + Vector3.new(0, 2, 0.15)), Color3.fromRGB(60, 60, 80), Enum.Material.Metal)
	elseif typeI == 25 then
		-- v6 Musee : fronton triangulaire, obelisque et bannieres
		wedge("Fronton", Vector3.new(largeur * 0.5, 3, profondeur * 0.5),
			CFrame.new(base + Vector3.new(0, hauteur + 1.5, 0)) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(235, 220, 190), Enum.Material.Marble)
		partie("Obelisque", Vector3.new(1.6, 9, 1.6), CFrame.new(base + Vector3.new(largeur / 2 + 3, 4.5, -profondeur / 2 + 2)), Color3.fromRGB(200, 185, 150), Enum.Material.Marble)
		partie("PointeObelisque", Vector3.new(1, 1.6, 1), CFrame.new(base + Vector3.new(largeur / 2 + 3, 9.5, -profondeur / 2 + 2)), Color3.fromRGB(255, 215, 90), Enum.Material.Metal)
		for dx = -1, 1, 2 do
			partie("BanniereMusee" .. dx, Vector3.new(1.6, 5, 0.3), CFrame.new(facade + Vector3.new(dx * largeur * 0.3, hauteur * 0.55, 0.15)), Color3.fromRGB(170, 60, 140), Enum.Material.Fabric)
		end
	elseif typeI == 26 then
		-- v7 Camping : deux tentes et feu de camp
		for dx = -1, 1, 2 do
			wedge("Tente" .. dx, Vector3.new(5, 3.2, 5),
				CFrame.new(base + Vector3.new(dx * 5, 1.6, profondeur / 2 + 3)) * CFrame.Angles(0, dx * 0.5, 0), Color3.fromRGB(230, 120, 100), Enum.Material.Fabric)
		end
		partie("FeuDeCamp", Vector3.new(1.6, 0.8, 1.6), CFrame.new(base + Vector3.new(0, 0.4, profondeur / 2 + 3)), Color3.fromRGB(255, 140, 50), Enum.Material.Neon)
		partie("Buche", Vector3.new(2.4, 0.5, 0.5), CFrame.new(base + Vector3.new(0, 0.25, profondeur / 2 + 4.5)), Color3.fromRGB(110, 75, 45), Enum.Material.Wood)
		partie("MatsCamping", Vector3.new(0.3, 4, 0.3), CFrame.new(base + Vector3.new(-largeur / 3, 2, -profondeur / 3)), Color3.fromRGB(150, 150, 160), Enum.Material.Metal)
		partie("Lampion", Vector3.new(0.9, 0.9, 0.9), CFrame.new(base + Vector3.new(-largeur / 3, 4.2, -profondeur / 3)), Color3.fromRGB(255, 220, 120), Enum.Material.Neon)
	elseif typeI == 27 then
		-- v7 Zoo : enclos, girafe et palmier
		for dx = -1, 1, 2 do
			partie("BarriereZoo" .. dx, Vector3.new(0.4, 2, profondeur * 0.8), CFrame.new(base + Vector3.new(dx * largeur * 0.4, 1, 0)), Color3.fromRGB(150, 110, 70), Enum.Material.Wood)
		end
		partie("CorpsGirafe", Vector3.new(4, 2.6, 6), CFrame.new(base + Vector3.new(-3, 3.3, 2)), Color3.fromRGB(220, 170, 90))
		partie("CouGirafe", Vector3.new(1.2, 5, 1.2), CFrame.new(base + Vector3.new(-4.5, 6.5, 2)), Color3.fromRGB(220, 170, 90))
		partie("TeteGirafe", Vector3.new(1.8, 1.4, 2.4), CFrame.new(base + Vector3.new(-4.5, 9.4, 2.6)), Color3.fromRGB(220, 170, 90))
		partie("BassinZoo", Vector3.new(6, 0.8, 4), CFrame.new(base + Vector3.new(5, 0.4, -2)), Color3.fromRGB(90, 180, 230), Enum.Material.Glass)
		partie("PanonceauZoo", Vector3.new(3, 1.2, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 1.5, 0.15)), Color3.fromRGB(120, 200, 120), Enum.Material.Neon)
	elseif typeI == 28 then
		-- v7 Aquaparc : piscine, deux toboggans et seau geant
		partie("PiscineAqua", Vector3.new(largeur * 0.7, 1, profondeur * 0.5), CFrame.new(base + Vector3.new(0, 0.5, profondeur / 2 + 4)), Color3.fromRGB(80, 190, 240), Enum.Material.Glass)
		for dx = -1, 1, 2 do
			wedge("Toboggan" .. dx, Vector3.new(3, 7, 8),
				CFrame.new(base + Vector3.new(dx * 6, 5.5, -2)) * CFrame.Angles(math.rad(-25), dx * 0.4, 0), Color3.fromRGB(250, 220, 90), Enum.Material.SmoothPlastic)
		end
		partie("SeauGeant", Vector3.new(3, 3, 3), CFrame.new(base + Vector3.new(0, hauteur + 2, -profondeur / 3)), Color3.fromRGB(240, 130, 90), Enum.Material.Metal)
		partie("BandeAqua", Vector3.new(largeur * 0.7, 1.2, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 1.6, 0.15)), Color3.fromRGB(120, 230, 255), Enum.Material.Neon)
	elseif typeI == 29 then
		-- v7 Centre spatial : fusee, tour de lancement et rampe
		partie("FuseeCorps", Vector3.new(4, hauteur * 1.2, 4), CFrame.new(base + Vector3.new(0, hauteur * 0.6 + 1, -profondeur / 3)), Color3.fromRGB(240, 240, 248))
		partie("FuseeCone", Vector3.new(3, 4, 3), CFrame.new(base + Vector3.new(0, hauteur * 1.2 + 3, -profondeur / 3)), Color3.fromRGB(220, 60, 60))
		partie("Fuselage", Vector3.new(0.8, 3, 0.8), CFrame.new(base + Vector3.new(0, 1.5, -profondeur / 3)), Color3.fromRGB(255, 160, 60), Enum.Material.Neon)
		partie("TourLancement", Vector3.new(1.6, hauteur * 1.3, 1.6), CFrame.new(base + Vector3.new(largeur / 3, hauteur * 0.65, -profondeur / 3)), Color3.fromRGB(190, 60, 50), Enum.Material.Metal)
		partie("Rampe", Vector3.new(largeur * 0.6, 0.6, 6), CFrame.new(base + Vector3.new(0, 0.3, profondeur / 2 + 3)), Color3.fromRGB(120, 120, 130), Enum.Material.Concrete)
	elseif typeI == 30 then
		-- v8 Entrepot : quai de chargement et caisses
		partie("QuaiChargement", Vector3.new(largeur * 0.6, 1.2, 4), CFrame.new(facade + Vector3.new(0, 0.6, 2)), Color3.fromRGB(120, 120, 128), Enum.Material.Concrete)
		partie("PorteEntrepot", Vector3.new(largeur * 0.55, 5, 0.4), CFrame.new(facade + Vector3.new(0, 2.5, 0.2)), Color3.fromRGB(200, 160, 60), Enum.Material.Metal)
		for i = 0, 2 do
			partie("Caisse" .. i, Vector3.new(2, 2, 2), CFrame.new(base + Vector3.new(-largeur / 3 + i * 2.5, 1, profondeur / 2 + 3)), Color3.fromRGB(180, 140, 90), Enum.Material.Wood)
		end
	elseif typeI == 31 then
		-- v8 Hangar d'avion : porte arquee + avion stationne devant
		partie("PorteHangar", Vector3.new(largeur * 0.8, hauteur * 0.7, 0.5), CFrame.new(facade + Vector3.new(0, hauteur * 0.35, 0.25)), Color3.fromRGB(140, 150, 165), Enum.Material.Metal)
		partie("FuselageAvion", Vector3.new(2.4, 2.4, 10), CFrame.new(base + Vector3.new(0, 2.2, profondeur / 2 + 6)), Color3.fromRGB(240, 240, 250), Enum.Material.SmoothPlastic)
		partie("AileAvion", Vector3.new(12, 0.4, 2.6), CFrame.new(base + Vector3.new(0, 2.2, profondeur / 2 + 6)), Color3.fromRGB(240, 240, 250), Enum.Material.SmoothPlastic)
		partie("QueueAvion", Vector3.new(0.4, 2.6, 2), CFrame.new(base + Vector3.new(0, 3.8, profondeur / 2 + 10.5)), Color3.fromRGB(220, 80, 80), Enum.Material.SmoothPlastic)
	elseif typeI == 32 then
		-- v8 Tour de controle : cabine vitree au sommet + radar
		partie("CabineControle", Vector3.new(largeur * 1.2, 4, profondeur * 1.2), CFrame.new(base + Vector3.new(0, hauteur + 2, 0)), Color3.fromRGB(140, 200, 250), Enum.Material.Glass)
		partie("ToitControle", Vector3.new(largeur * 1.4, 0.6, profondeur * 1.4), CFrame.new(base + Vector3.new(0, hauteur + 4.3, 0)), Color3.fromRGB(90, 90, 100), Enum.Material.Metal)
		partie("MastRadar", Vector3.new(0.4, 3, 0.4), CFrame.new(base + Vector3.new(0, hauteur + 6, 0)), Color3.fromRGB(180, 180, 190), Enum.Material.Metal)
		partie("Radar", Vector3.new(3.4, 0.5, 1.6), CFrame.new(base + Vector3.new(0, hauteur + 7.2, 0)), Color3.fromRGB(240, 240, 250), Enum.Material.Metal)
	elseif typeI == 33 then
		-- v8 Concession : vitrine + deux voitures exposees
		partie("VitrineConcession", Vector3.new(largeur * 0.85, hauteur * 0.6, 0.3), CFrame.new(facade + Vector3.new(0, hauteur * 0.35, 0.15)), fenetre, Enum.Material.Glass)
		partie("BandeauConcession", Vector3.new(largeur * 0.85, 1.4, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 1, 0.15)), Color3.fromRGB(255, 210, 80), Enum.Material.Neon)
		for i = -1, 1, 2 do
			partie("VoitureExpo" .. i, Vector3.new(4.4, 1.4, 8), CFrame.new(base + Vector3.new(i * 5, 0.9, profondeur / 2 + 5)), i == 1 and Color3.fromRGB(220, 60, 60) or Color3.fromRGB(60, 120, 220), Enum.Material.SmoothPlastic)
		end
	elseif typeI == 34 then
		-- v10 Raffinerie : cuves, tuyaux et flamme
		partie("Cuve1", Vector3.new(5, 8, 5), CFrame.new(base + Vector3.new(-largeur / 3, 4, -profondeur / 3)), Color3.fromRGB(210, 150, 80), Enum.Material.Metal)
		partie("Cuve2", Vector3.new(4, 6, 4), CFrame.new(base + Vector3.new(largeur / 3, 3, -profondeur / 3)), Color3.fromRGB(190, 140, 90), Enum.Material.Metal)
		partie("Tuyau", Vector3.new(largeur * 0.8, 0.8, 0.8), CFrame.new(base + Vector3.new(0, 7, -profondeur / 3)), Color3.fromRGB(150, 150, 160), Enum.Material.Metal)
		partie("FlammeRaffinerie", Vector3.new(1.2, 2.4, 1.2), CFrame.new(base + Vector3.new(0, hauteur + 1.2, 0)), Color3.fromRGB(255, 160, 60), Enum.Material.Neon)
		partie("BandeRaffinerie", Vector3.new(largeur * 0.6, 1, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 1.5, 0.15)), Color3.fromRGB(255, 140, 60), Enum.Material.Neon)
	elseif typeI == 35 then
		-- v10 Usine high-tech : cube de verre, antenne et neons cyan
		partie("CubeVerre", Vector3.new(largeur * 0.5, hauteur * 0.4, profondeur * 0.5), CFrame.new(base + Vector3.new(0, hauteur + hauteur * 0.2, 0)), Color3.fromRGB(150, 240, 255), Enum.Material.Glass)
		partie("AntenneTech", Vector3.new(0.3, 6, 0.3), CFrame.new(base + Vector3.new(largeur / 4, hauteur + hauteur * 0.4 + 3, 0)), Color3.fromRGB(180, 180, 190), Enum.Material.Metal)
		partie("BulleTech", Vector3.new(1.4, 1.4, 1.4), CFrame.new(base + Vector3.new(largeur / 4, hauteur + hauteur * 0.4 + 6.6, 0)), Color3.fromRGB(120, 255, 240), Enum.Material.Neon)
		partie("BandeTech", Vector3.new(largeur * 0.85, 0.8, 0.3), CFrame.new(facade + Vector3.new(0, hauteur * 0.6, 0.15)), Color3.fromRGB(120, 255, 240), Enum.Material.Neon)
		partie("BandeTech2", Vector3.new(largeur * 0.85, 0.8, 0.3), CFrame.new(facade + Vector3.new(0, hauteur * 0.3, 0.15)), Color3.fromRGB(120, 255, 240), Enum.Material.Neon)
	elseif typeI == 36 then
		-- v11 Palais des congres : dome, sphere neon et drapeaux
		partie("DomeCongres", Vector3.new(largeur * 0.7, 6, profondeur * 0.7), CFrame.new(base + Vector3.new(0, hauteur + 3, 0)), Color3.fromRGB(230, 220, 250), Enum.Material.SmoothPlastic)
		partie("SphereCongres", Vector3.new(4, 4, 4), CFrame.new(base + Vector3.new(0, hauteur + 7.5, 0)), Color3.fromRGB(240, 200, 255), Enum.Material.Neon)
		for i = -1, 1 do
			partie("DrapeauCongres" .. i, Vector3.new(0.2, 5, 0.2), CFrame.new(base + Vector3.new(i * largeur / 2.6, hauteur + 2.5, profondeur / 2 + 2)), Color3.fromRGB(200, 200, 210), Enum.Material.Metal)
		end
		partie("BandeCongres", Vector3.new(largeur * 0.8, 1, 0.3), CFrame.new(facade + Vector3.new(0, hauteur - 1.5, 0.15)), Color3.fromRGB(220, 160, 255), Enum.Material.Neon)
	elseif typeI == 37 then
		-- v11 Banque d'investissement : colonnes de marbre + coffre geant
		for i = -2, 2 do
			partie("ColonneBanque" .. i, Vector3.new(1.6, hauteur, 1.6), CFrame.new(base + Vector3.new(i * largeur / 3, hauteur / 2, profondeur / 2 + 1)), Color3.fromRGB(230, 230, 240), Enum.Material.Marble)
		end
		partie("CoffreBanque", Vector3.new(6, 6, 6), CFrame.new(base + Vector3.new(0, 3, 0)), Color3.fromRGB(120, 140, 160), Enum.Material.Metal)
		partie("SymboleDollar", Vector3.new(3, 3, 0.4), CFrame.new(facade + Vector3.new(0, hauteur * 0.6, 0.3)), Color3.fromRGB(255, 220, 90), Enum.Material.Neon)
		partie("AntenneBanque", Vector3.new(0.3, 5, 0.3), CFrame.new(base + Vector3.new(0, hauteur + 2.5, 0)), Color3.fromRGB(180, 180, 190), Enum.Material.Metal)
	elseif typeI == 38 then
		-- v11 Megapole de cristal : cristaux geants au sommet
		partie("Cristal1", Vector3.new(3, 10, 3), CFrame.new(base + Vector3.new(-largeur / 4, hauteur + 4, 0)) * CFrame.Angles(0, 0, math.rad(12)), Color3.fromRGB(160, 240, 255), Enum.Material.Neon)
		partie("Cristal2", Vector3.new(2.4, 7, 2.4), CFrame.new(base + Vector3.new(largeur / 4, hauteur + 3, 0)) * CFrame.Angles(0, 0, math.rad(-15)), Color3.fromRGB(200, 250, 255), Enum.Material.Neon)
		partie("AnneauCristal", Vector3.new(largeur * 1.1, 0.8, profondeur * 1.1), CFrame.new(base + Vector3.new(0, hauteur * 0.75, 0)), Color3.fromRGB(140, 220, 255), Enum.Material.Neon)
		partie("BaseCristal", Vector3.new(largeur * 0.9, 1.2, profondeur * 0.9), CFrame.new(base + Vector3.new(0, 0.6, 0)), Color3.fromRGB(120, 200, 240), Enum.Material.Glass)
	elseif typeI == 39 then
		-- v11 Tour Infinity : sections tournantes et pointe laser
		partie("SectionInf1", Vector3.new(largeur * 0.6, hauteur * 0.3, profondeur * 0.6), CFrame.new(base + Vector3.new(0, hauteur * 0.55, 0)) * CFrame.Angles(0, math.rad(25), 0), Color3.fromRGB(255, 210, 245), Enum.Material.Glass)
		partie("SectionInf2", Vector3.new(largeur * 0.45, hauteur * 0.25, profondeur * 0.45), CFrame.new(base + Vector3.new(0, hauteur * 0.85, 0)) * CFrame.Angles(0, math.rad(-20), 0), Color3.fromRGB(255, 170, 230), Enum.Material.Neon)
		partie("PointeInfinity", Vector3.new(1, 8, 1), CFrame.new(base + Vector3.new(0, hauteur + 4, 0)), Color3.fromRGB(255, 220, 250), Enum.Material.Neon)
		partie("BouleInfinity", Vector3.new(2.4, 2.4, 2.4), CFrame.new(base + Vector3.new(0, hauteur + 9, 0)), Color3.fromRGB(255, 150, 220), Enum.Material.Neon)
		partie("EntreeInfinity", Vector3.new(largeur * 0.5, 5, 0.4), CFrame.new(facade + Vector3.new(0, 2.5, 0.2)), Color3.fromRGB(255, 200, 240), Enum.Material.Glass)
	elseif typeI == 40 then
		-- v13 Eolienne geante : mat, nacelle et trois pales
		partie("MastEolienne", Vector3.new(1.6, hauteur, 1.6), CFrame.new(base + Vector3.new(0, hauteur / 2, 0)), Color3.fromRGB(240, 240, 245), Enum.Material.SmoothPlastic)
		partie("NacelleEolienne", Vector3.new(3, 2, 2), CFrame.new(base + Vector3.new(0, hauteur, 0)), Color3.fromRGB(220, 220, 230), Enum.Material.Metal)
		for i = 0, 2 do
			partie("Pale" .. i, Vector3.new(0.4, hauteur * 0.55, 1.2), CFrame.new(base + Vector3.new(0, hauteur, 0)) * CFrame.Angles(0, 0, math.rad(i * 120)) * CFrame.new(0, hauteur * 0.3, 0), Color3.fromRGB(250, 250, 255), Enum.Material.SmoothPlastic)
		end
		partie("BulleEolienne", Vector3.new(1, 1, 1), CFrame.new(base + Vector3.new(0, hauteur + 1, 0)), Color3.fromRGB(120, 200, 255), Enum.Material.Neon)
	elseif typeI == 41 then
		-- v13 Centrale solaire : rangees de panneaux inclines
		for i = -1, 1 do
			partie("PanneauSolaire" .. i, Vector3.new(largeur * 0.8, 0.4, 3), CFrame.new(base + Vector3.new(0, 2.2, i * 5)) * CFrame.Angles(math.rad(-25), 0, 0), Color3.fromRGB(40, 70, 140), Enum.Material.Glass)
			partie("PiedSolaire" .. i, Vector3.new(0.5, 2, 0.5), CFrame.new(base + Vector3.new(0, 1, i * 5)), Color3.fromRGB(120, 120, 130), Enum.Material.Metal)
		end
		partie("LocalTechnique", Vector3.new(5, 4, 5), CFrame.new(base + Vector3.new(-largeur / 3, 2, profondeur / 3)), Color3.fromRGB(200, 200, 210), Enum.Material.Metal)
		partie("BandeSolaire", Vector3.new(largeur * 0.5, 0.8, 0.3), CFrame.new(facade + Vector3.new(0, 2, 0.15)), Color3.fromRGB(255, 230, 120), Enum.Material.Neon)
	elseif typeI == 42 then
		-- v13 Centrale nucleaire : tours de refroidissement et dome
		for i = -1, 1, 2 do
			partie("TourVapeur" .. i, Vector3.new(6, 14, 6), CFrame.new(base + Vector3.new(i * largeur / 3, 7, -profondeur / 4)), Color3.fromRGB(225, 225, 230), Enum.Material.Concrete)
		end
		partie("Vapeur1", Vector3.new(4, 4, 4), CFrame.new(base + Vector3.new(-largeur / 3, 16, -profondeur / 4)), Color3.fromRGB(240, 245, 250), Enum.Material.Neon)
		partie("Vapeur2", Vector3.new(3, 3, 3), CFrame.new(base + Vector3.new(largeur / 3, 15, -profondeur / 4)), Color3.fromRGB(240, 245, 250), Enum.Material.Neon)
		partie("DomeNucleaire", Vector3.new(largeur * 0.6, 8, largeur * 0.6), CFrame.new(base + Vector3.new(0, 4, profondeur / 4)), Color3.fromRGB(180, 200, 190), Enum.Material.SmoothPlastic)
		partie("VoyantNucleaire", Vector3.new(1.4, 1.4, 1.4), CFrame.new(base + Vector3.new(0, 9, profondeur / 4)), Color3.fromRGB(120, 255, 120), Enum.Material.Neon)
		partie("PanneauDanger", Vector3.new(3, 3, 0.3), CFrame.new(facade + Vector3.new(0, 3, 0.15)), Color3.fromRGB(250, 220, 60), Enum.Material.Neon)
	elseif typeI == 43 then
		-- v13 Club de plage : parasols, palmiers et piscine
		for i = -1, 1 do
			partie("Parasol" .. i, Vector3.new(5, 0.4, 5), CFrame.new(base + Vector3.new(i * largeur / 3, 4, profondeur / 2 + 4)), i == 0 and Color3.fromRGB(240, 90, 90) or Color3.fromRGB(250, 220, 90), Enum.Material.Fabric)
			partie("MastParasol" .. i, Vector3.new(0.3, 4, 0.3), CFrame.new(base + Vector3.new(i * largeur / 3, 2, profondeur / 2 + 4)), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic)
		end
		for i = -1, 1, 2 do
			partie("Palmier" .. i, Vector3.new(1, 8, 1), CFrame.new(base + Vector3.new(i * (largeur / 2 + 2), 4, -profondeur / 2)), Color3.fromRGB(140, 100, 60), Enum.Material.Wood)
			partie("Feuillage" .. i, Vector3.new(5, 1, 5), CFrame.new(base + Vector3.new(i * (largeur / 2 + 2), 8.5, -profondeur / 2)), Color3.fromRGB(90, 180, 80), Enum.Material.Grass)
		end
		partie("PiscineClub", Vector3.new(largeur * 0.5, 0.6, profondeur * 0.4), CFrame.new(base + Vector3.new(0, 0.3, profondeur / 2 + 8)), Color3.fromRGB(90, 190, 230), Enum.Material.Glass)
	elseif typeI >= 14 then
		-- Batiments de luxe : colonnes dorees + boule doree au sommet
		for dx = -1, 1, 2 do
			for dz = -1, 1, 2 do
				partie("ColonneDoree", Vector3.new(1.4, math.min(hauteur, 8), 1.4), CFrame.new(base + Vector3.new(dx * (largeur / 2 - 1), math.min(hauteur, 8) / 2, dz * (profondeur / 2 - 1))), Color3.fromRGB(255, 215, 90), Enum.Material.Metal)
			end
		end
		partie("BouleDoree", Vector3.new(3, 3, 3), CFrame.new(base + Vector3.new(0, hauteur + 2, 0)), Color3.fromRGB(255, 215, 90), Enum.Material.Neon)
	end
	-- v8 : decoration signature propre a chaque quartier
	local quartierDecor = quartiersParIndex(donnees.index)
	if quartierDecor == "Populaire" then
		-- jardinet fleuri devant chaque maison
		partie("Jardinet", Vector3.new(4, 0.4, 3), CFrame.new(base + Vector3.new(largeur / 2 + 3, 0.2, profondeur / 2 + 2)), Color3.fromRGB(100, 160, 80), Enum.Material.Grass)
		local couleursFleurs = {Color3.fromRGB(240, 100, 140), Color3.fromRGB(250, 220, 90), Color3.fromRGB(150, 120, 240)}
		for i = 1, 3 do
			partie("FleurJardinet" .. i, Vector3.new(0.8, 0.8, 0.8), CFrame.new(base + Vector3.new(largeur / 2 + 2 + i, 0.8, profondeur / 2 + 1.5 + (i % 2))), couleursFleurs[i])
		end
	elseif quartierDecor == "Affaires" then
		-- mat avec banniere bleu acier
		partie("MatBanniere", Vector3.new(0.3, 8, 0.3), CFrame.new(base + Vector3.new(largeur / 2 + 2, 4, -profondeur / 2 + 1)), Color3.fromRGB(150, 150, 160), Enum.Material.Metal)
		partie("BanniereAffaires", Vector3.new(0.2, 2, 3), CFrame.new(base + Vector3.new(largeur / 2 + 2, 7, -profondeur / 2 + 2.5)), Color3.fromRGB(70, 130, 200), Enum.Material.Fabric)
	elseif quartierDecor == "Premium" then
		-- fontaine en marbre
		partie("BassinFontaine", Vector3.new(5, 1, 5), CFrame.new(base + Vector3.new(largeur / 2 + 4, 0.5, 0)), Color3.fromRGB(190, 190, 200), Enum.Material.Marble)
		partie("JetFontaine", Vector3.new(1.2, 3, 1.2), CFrame.new(base + Vector3.new(largeur / 2 + 4, 2, 0)), Color3.fromRGB(130, 200, 250), Enum.Material.Glass)
	elseif quartierDecor == "Gratte-ciel" then
		-- parvis dore avec mat dore
		partie("ParvisDore", Vector3.new(6, 0.3, 6), CFrame.new(base + Vector3.new(largeur / 2 + 4, 0.15, 0)), Color3.fromRGB(230, 200, 120), Enum.Material.Marble)
		partie("MatDore", Vector3.new(0.3, 9, 0.3), CFrame.new(base + Vector3.new(largeur / 2 + 4, 4.8, 0)), Color3.fromRGB(255, 215, 90), Enum.Material.Metal)
	elseif quartierDecor == "Culturel" then
		-- statue sur piedestal
		partie("Piedestal", Vector3.new(2.4, 2.4, 2.4), CFrame.new(base + Vector3.new(largeur / 2 + 3, 1.2, 0)), Color3.fromRGB(230, 225, 210), Enum.Material.Marble)
		partie("Statue", Vector3.new(1.6, 2.4, 1.6), CFrame.new(base + Vector3.new(largeur / 2 + 3, 3.6, 0)), Color3.fromRGB(200, 190, 170), Enum.Material.Marble)
	elseif quartierDecor == "Commerce" then
		-- totem promo orange
		partie("TotemPromo", Vector3.new(3, 5, 0.4), CFrame.new(base + Vector3.new(largeur / 2 + 3, 2.5, profondeur / 2 + 2)), Color3.fromRGB(250, 140, 50))
		partie("TxtPromo", Vector3.new(2.4, 1.2, 0.3), CFrame.new(base + Vector3.new(largeur / 2 + 3, 3.5, profondeur / 2 + 2.1)), Color3.fromRGB(255, 255, 255), Enum.Material.Neon)
	elseif quartierDecor == "Village" then
		-- petit puits en pierre avec toit
		partie("Puits", Vector3.new(2.6, 2, 2.6), CFrame.new(base + Vector3.new(largeur / 2 + 3, 1, 0)), Color3.fromRGB(150, 150, 155), Enum.Material.Slate)
		wedge("ToitPuits", Vector3.new(3.2, 1.4, 3.2), CFrame.new(base + Vector3.new(largeur / 2 + 3, 2.7, 0)) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(160, 90, 60), Enum.Material.Wood)
	elseif quartierDecor == "Loisirs" then
		-- ballon de plage geant
		partie("BallonPlage", Vector3.new(3, 3, 3), CFrame.new(base + Vector3.new(largeur / 2 + 3, 1.5, 0)), Color3.fromRGB(250, 120, 120))
		partie("BallonRaye", Vector3.new(3.05, 1, 3.05), CFrame.new(base + Vector3.new(largeur / 2 + 3, 1.5, 0)), Color3.fromRGB(250, 240, 240))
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

	-- v13.1 : fenetres en etages reguliers (silhouette plus realiste)
	local nbBandes = math.min(5, math.max(1, math.floor(hauteur / 6)))
	for i = 1, nbBandes do
		local bande = Instance.new("Part")
		bande.Name = "Fenetres" .. i
		bande.Anchored = true
		bande.Size = Vector3.new(largeur + 0.2, math.max(0.8, hauteur * 0.06), profondeur + 0.2)
		local progression = (nbBandes > 1) and ((i - 1) / (nbBandes - 1)) or 0.5
		bande.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur * (0.2 + 0.65 * progression), 0))
		bande.Color = Color3.fromRGB(255, 230, 150)
		bande.Material = Enum.Material.Neon
		bande.Parent = modele
	end

	local toit = Instance.new("Part")
	toit.Name = "Toit"
	toit.Anchored = true
	toit.Size = Vector3.new(largeur + 2, 1, profondeur + 2)
	toit.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur + 0.5, 0))
	toit.Color = Color3.fromRGB(55, 55, 60)
	toit.Material = Enum.Material.Slate
	toit.Parent = modele

	-- v13.1 : silhouettes plus distinctives selon la taille
	if hauteur >= 18 then
		-- grand batiment : etage en retrait au sommet (silhouette en marches)
		local retrait = Instance.new("Part")
		retrait.Name = "EtageSuperieur"
		retrait.Anchored = true
		retrait.TopSurface = Enum.SurfaceType.Smooth
		retrait.BottomSurface = Enum.SurfaceType.Smooth
		retrait.Size = Vector3.new(largeur * 0.6, math.max(3, hauteur * 0.18), profondeur * 0.6)
		retrait.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur + retrait.Size.Y / 2 + 0.5, 0))
		retrait.Color = t.couleur
		retrait.Material = Enum.Material.SmoothPlastic
		retrait.Parent = modele
		local helisege = Instance.new("Part")
		helisege.Name = "MarqueurHelisege"
		helisege.Anchored = true
		helisege.Size = Vector3.new(2, 0.4, 2)
		helisege.CFrame = CFrame.new(donnees.position + Vector3.new(0, 1 + hauteur + retrait.Size.Y + 1.5, 0))
		helisege.Color = Color3.fromRGB(255, 90, 90)
		helisege.Material = Enum.Material.Neon
		helisege.Parent = modele
	else
		-- petit batiment : blocs techniques sur le toit
		for i = -1, 1, 2 do
			local clim = Instance.new("Part")
			clim.Name = "ClimToit" .. i
			clim.Anchored = true
			clim.Size = Vector3.new(1.5, 1, 1.5)
			clim.CFrame = CFrame.new(donnees.position + Vector3.new(i * largeur / 4, 1 + hauteur + 1, 0))
			clim.Color = Color3.fromRGB(150, 150, 158)
			clim.Material = Enum.Material.Metal
			clim.Parent = modele
		end
	end

	-- v5 : vraie forme de batiment (porte, fenetres, toit, details selon le type)
	decorerBatiment(donnees, modele, t, donnees.position, hauteur, largeur, profondeur)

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
	-- v3 : reapplique couleur/skin/nom/panneau/amenagements sauvegardes
	if appliquerPersonnalisation then
		appliquerPersonnalisation(donnees)
	end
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
	-- v3 : reapplique couleur/skin/nom/panneau/amenagements sauvegardes
	if appliquerPersonnalisation then
		appliquerPersonnalisation(donnees)
	end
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
		elseif donnees.typeIndex == 19 then
			-- v6 : terrain vide -> ouvre le menu de construction
			donnees.promptPrincipal.ActionText = "Construire un batiment (E)"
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

-- ============================================================ v5 : tutoriel de depart
local TUTORIEL_OBJECTIFS = {
	[1] = "Etape 2 : attends que le loyer s'accumule puis appuie sur E devant ton batiment pour le COLLECTER.",
	[2] = "Etape 3 : appuie sur T devant ton batiment pour l'AMELIORER (+50 % de loyer par niveau).",
}
local function avancerTutoriel(joueur, d)
	d.tutoriel = d.tutoriel or {etape = 0, fait = false}
	d.tutoriel.etape = (d.tutoriel.etape or 0) + 1
	if d.tutoriel.etape >= 3 then
		d.tutoriel.fait = true
		definirArgent(joueur, d.argent + 5000)
		notifier(joueur, "TUTORIEL TERMINE ! Voila 5 000 $ de bonus. Explore les 4 quartiers, la banque, les encheres, le casino et l'ile de luxe !", true)
		if gagnerXP then
			gagnerXP(joueur, 50)
		end
		if enregistrerJournal then
			enregistrerJournal(joueur, "Tutoriel termine : +5 000 $")
		end
	else
		notifier(joueur, "TUTORIEL : " .. (TUTORIEL_OBJECTIFS[d.tutoriel.etape] or ""), true)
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
	-- v6 : efface le decor du terrain vide
	if donnees.lotDecor then
		donnees.lotDecor:Destroy()
		donnees.lotDecor = nil
	end
	-- v8 : efface la boutique d'avion et le prompt de production
	if donnees.boutiqueAvion then
		donnees.boutiqueAvion:Destroy()
		donnees.boutiqueAvion = nil
	end
	if donnees.promptVente then
		donnees.promptVente:Destroy()
		donnees.promptVente = nil
	end
	donnees.stock = 0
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
	-- v4 : l'ile de luxe se debloque apres une reincarnation (sauf admin)
	if donnees.villeLuxe and (d.reincarnations or 0) < 1 and not isAdmin(joueur) then
		notifier(joueur, "L'ile de luxe se debloque apres ta premiere REINCARNATION !", false)
		return
	end
	-- v4 : la cite flottante demande deux reincarnations (sauf admin)
	if donnees.villeFlottante and (d.reincarnations or 0) < 2 and not isAdmin(joueur) then
		notifier(joueur, "La cite flottante se debloque apres ta DEUXIEME reincarnation !", false)
		return
	end
	-- v10 : Ville Futura, trois reincarnations
	if donnees.villeFutura and (d.reincarnations or 0) < 3 and not isAdmin(joueur) then
		notifier(joueur, "La Ville Futura se debloque apres ta TROISIEME reincarnation !", false)
		return
	end
	-- v10 : Colonia, la ville spatiale, cinq reincarnations
	if donnees.villeColonia and (d.reincarnations or 0) < 5 and not isAdmin(joueur) then
		notifier(joueur, "Colonia se debloque apres ta CINQUIEME reincarnation !", false)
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
	elseif donnees.typeIndex == 19 then
		-- v6 : terrain vide constructible, pas de batiment pour l'instant
		creerTerrainVide(donnees)
	else
		creerBatiment(donnees)
		jouerConstruction(donnees, TYPES_BATIMENTS[donnees.typeIndex].phases == true)
		-- v8 : usines/entrepots produisent des articles, le hangar offre une boutique d'avion
		if donnees.typeIndex == 9 or donnees.typeIndex == 30 or donnees.typeIndex == 34 or donnees.typeIndex == 35 then
			creerPromptVente(donnees)
		end
		if donnees.typeIndex == 31 then
			creerBoutiqueAvion(donnees)
		end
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
	-- v4 : statistiques et journal
	d.stats = d.stats or {}
	d.stats.totalDepense = (d.stats.totalDepense or 0) + prix
	if enregistrerJournal then
		enregistrerJournal(joueur, "Achat : " .. t.nom .. " (" .. formatMontant(prix) .. " $)")
	end
	-- v5 : tutoriel - etape 1 reussie (premier achat)
	if d.tutoriel and not d.tutoriel.fait and (d.tutoriel.etape or 0) == 0 then
		avancerTutoriel(joueur, d)
	end
	-- v3 : XP, quete et trophees
	if gagnerXP then
		gagnerXP(joueur, 15)
	end
	if d.quete and d.quete.type == "acheter" and not d.quete.faite and os.date("%j") == d.quete.jour then
		d.quete.progression = (d.quete.progression or 0) + 1
		if d.quete.progression >= d.quete.objectif then
			notifier(joueur, "Quete accomplie ! Ouvre le panneau Progression pour la reclamer.", true)
		end
	end
	if verifierTrophees then
		verifierTrophees(joueur)
	end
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
	-- v3 : manifestation bloque la collecte du quartier
	if etatMonde.manifestation and os.clock() < etatMonde.manifestation.expire
		and math.ceil((donnees.index or 1) / 6) == etatMonde.manifestation.ligne then
		notifier(joueur, "Une manifestation bloque ce quartier ! Reviens dans " .. math.ceil(etatMonde.manifestation.expire - os.clock()) .. " s.", false)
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
	-- v3 : streak de collecte, XP, quete
	local maintenant = os.clock()
	if d.streak and maintenant - (d.streak.dernier or 0) < 300 then
		d.streak.nombre = (d.streak.nombre or 0) + 1
		local bonus = math.floor(montant * 0.05 * math.min(d.streak.nombre, 20))
		if bonus > 0 then
			definirArgent(joueur, d.argent + bonus)
		end
		if d.streak.nombre % 5 == 0 then
			notifier(joueur, "Streak de collecte x" .. d.streak.nombre .. " ! Bonus +" .. formatMontant(bonus) .. " $", true)
		end
	else
		d.streak = d.streak or {nombre = 0, dernier = 0}
		d.streak.nombre = 1
	end
	d.streak.dernier = maintenant
	d.stats = d.stats or {}
	d.stats.totalCollecte = (d.stats.totalCollecte or 0) + montant
	-- v5 : tutoriel - etape 2 reussie (premiere collecte)
	if d.tutoriel and not d.tutoriel.fait and (d.tutoriel.etape or 0) == 1 then
		avancerTutoriel(joueur, d)
	end
	-- v7 : contrats immobiliers
	if avancerContrat then
		avancerContrat(joueur, d, "collecter", 1)
	end
	if gagnerXP then
		gagnerXP(joueur, 5)
	end
	if d.quete and d.quete.type == "collecter" and not d.quete.faite and os.date("%j") == d.quete.jour then
		d.quete.progression = (d.quete.progression or 0) + 1
		if d.quete.progression >= d.quete.objectif then
			notifier(joueur, "Quete accomplie ! Ouvre le panneau Progression pour la reclamer.", true)
		end
	end
	if donnees.speciale == "stade" and estSamedi() then
		d.stadeSamediFait = true
	end
	if verifierTrophees then
		verifierTrophees(joueur)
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
	-- v5 : tutoriel - etape 3 reussie (premiere amelioration)
	if d.tutoriel and not d.tutoriel.fait and (d.tutoriel.etape or 0) == 2 then
		avancerTutoriel(joueur, d)
	end
	-- v7 : contrats immobiliers (objectif de niveau)
	if avancerContrat then
		avancerContrat(joueur, d, "niveau", donnees.niveau)
	end
	-- v3 : XP et trophees
	if gagnerXP then
		gagnerXP(joueur, 10)
	end
	if verifierTrophees then
		verifierTrophees(joueur)
	end
end

local function vendre(joueur, donnees)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	if donnees.etat ~= "possede" or donnees.proprietaire ~= joueur then
		return
	end
	local taux = tauxReventeActuel and tauxReventeActuel(joueur) or TAUX_REVENTE
	local remboursement = math.floor(donnees.investi * taux)
	definirArgent(joueur, d.argent + remboursement)
	notifier(joueur, "Tu as vendu " .. defParcelle(donnees).nom .. " pour " .. formatMontant(remboursement) .. " $.", true)
	-- v4 : historique de revente (prix paye vs prix vendu) + journal
	d.historiqueVentes = d.historiqueVentes or {}
	table.insert(d.historiqueVentes, 1, {nom = defParcelle(donnees).nom, paye = math.floor(donnees.investi), vendu = remboursement})
	if #d.historiqueVentes > 15 then
		table.remove(d.historiqueVentes)
	end
	d.stats = d.stats or {}
	d.stats.totalRevente = (d.stats.totalRevente or 0) + remboursement
	if enregistrerJournal then
		enregistrerJournal(joueur, "Vente : " .. defParcelle(donnees).nom .. " (" .. formatMontant(remboursement) .. " $)")
	end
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
			-- v5 : quartiers par niveaux de prix (pas cher -> tres cher)
			local typesParQuartier = {
				{1, 2, 3, 1, 2, 3}, -- ligne 1 : Quartier Populaire (pas cher)
				{3, 4, 5, 3, 4, 5}, -- ligne 2 : Quartier des Affaires (moyen)
				{5, 6, 7, 5, 6, 7}, -- ligne 3 : Quartier Premium (cher)
				{7, 8, 7, 8, 7, 8}, -- ligne 4 : Quartier des Gratte-ciel (tres cher)
			}
			typeIndex = typesParQuartier[ligne][colonne]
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
			elseif donnees.etat == "possede" and donnees.typeIndex == 19 then
				ouvrirMenuConstruire(joueur, donnees)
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

-- ============================================================ v5 : panneaux des quartiers
local NOMS_QUARTIERS = {
	"QUARTIER POPULAIRE\nPas cher : 1k - 15k $",
	"QUARTIER DES AFFAIRES\nMoyen : 15k - 150k $",
	"QUARTIER PREMIUM\nCher : 150k - 1M $",
	"QUARTIER DES GRATTE-CIEL\nTres cher : 1M - 2M $",
}
for ligneQ, nomQ in ipairs(NOMS_QUARTIERS) do
	local poteau = Instance.new("Part")
	poteau.Anchored = true
	poteau.Size = Vector3.new(1, 12, 1)
	poteau.Color = Color3.fromRGB(60, 60, 65)
	poteau.Material = Enum.Material.Metal
	poteau.CFrame = CFrame.new(-130, 6, (ligneQ - 2.5) * 54)
	poteau.Parent = ville
	local panneauQ = Instance.new("BillboardGui")
	panneauQ.Size = UDim2.new(0, 260, 0, 80)
	panneauQ.StudsOffsetWorldSpace = Vector3.new(0, 8, 0)
	panneauQ.MaxDistance = 250
	panneauQ.AlwaysOnTop = false
	panneauQ.Adornee = poteau
	panneauQ.Parent = poteau
	local etiquetteQ = Instance.new("TextLabel")
	etiquetteQ.Size = UDim2.new(1, 0, 1, 0)
	etiquetteQ.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	etiquetteQ.BackgroundTransparency = 0.15
	etiquetteQ.TextColor3 = Color3.fromRGB(255, 215, 90)
	etiquetteQ.TextSize = 15
	etiquetteQ.Font = Enum.Font.GothamBold
	etiquetteQ.TextWrapped = true
	etiquetteQ.Text = nomQ
	etiquetteQ.Parent = panneauQ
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
			local effondrementActif = etatMonde.evenement and etatMonde.evenement.type == "effondrement" and os.clock() < etatMonde.evenement.expire
			if effondrementActif then
				m.mult = 0.6 -- marche en chute libre pendant l'effondrement
				m.etat = "Crise"
			else
				m.mult = m.mult + (math.random() - 0.5) * 0.15 + (1 - m.mult) * 0.05
				m.mult = math.clamp(m.mult, 0.6, 1.8)
			end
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
			local pretes = nil
			for _, donnees in ipairs(parcelles) do
				if donnees.etat == "possede" and (donnees.loyer or 0) >= 1
					and (donnees.proprietaire == joueur or donnees.coproprietaire == joueur) then
					pretes = pretes or {}
					table.insert(pretes, {i = donnees.index, x = donnees.position.X, z = donnees.position.Z})
					if #pretes >= 30 then
						break
					end
				end
			end
			-- v4 : proprietes du joueur pour la mini-carte (feature 70)
			local proprietes = nil
			for _, donnees in ipairs(parcelles) do
				if donnees.etat == "possede" and (donnees.proprietaire == joueur or donnees.coproprietaire == joueur) then
					proprietes = proprietes or {}
					table.insert(proprietes, {x = donnees.position.X, z = donnees.position.Z})
				end
			end
			RemoteInfoMonde:FireClient(joueur, {
				jour = jour,
				marcheMult = etatMonde.marche.mult,
				marcheEtat = etatMonde.marche.etat,
				inflation = etatMonde.inflation,
				enchere = enchereInfo,
				fiscalite = fiscalInfo,
				evenement = etatMonde.evenement and etatMonde.evenement.type,
				evenementFin = etatMonde.evenement and math.max(0, math.floor(etatMonde.evenement.expire - os.clock())),
				-- v4 : loyers prets (fleches) + meteo pour l'interface
				pretes = pretes,
				meteo = etatMonde.meteo and etatMonde.meteo.type or "clair",
				proprietes = proprietes,
				-- v11 : actualite economique
				actus = actusDuMoment,
				-- v12 : vote de la ville
				vote = voteActuel,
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
				elseif declencherIncendie then
					-- v3 : incendie avec extincteur manuel (20 s pour eteindre)
					declencherIncendie(donnees)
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
			-- v3 : recharge la personnalisation avant la creation du batiment
			donnees.addons = nil
			donnees.couleur = nil
			donnees.skin = nil
			donnees.nomCustom = nil
			donnees.panneauAd = nil
			if info.jardin or info.piscine or info.vip or info.deco then
				donnees.addons = {}
				donnees.addons.jardin = info.jardin or nil
				donnees.addons.piscine = info.piscine or nil
				donnees.addons.vip = info.vip or nil
				donnees.addons.deco = info.deco or nil
			end
			if info.nm then
				donnees.nomCustom = info.nm
			end
			if info.ad then
				donnees.panneauAd = info.ad
			end
			if info.sk then
				donnees.skin = info.sk
			end
			if info.c then
				local r, g, b = tostring(info.c):match("([%d%.eE%-]+),([%d%.eE%-]+),([%d%.eE%-]+)")
				if r and g and b then
					donnees.couleur = Color3.new(tonumber(r), tonumber(g), tonumber(b))
				end
			end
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
			elseif info.t == 19 then
				-- v6 : terrain vide sauvegarde, on recree le lot sans batiment
				donnees.etat = "possede"
				donnees.proprietaire = joueur
				donnees.typeIndex = 19
				donnees.niveau = 1
				donnees.investi = tonumber(info.i) or TYPES_BATIMENTS[19].prix
				donnees.loyer = 0
				creerTerrainVide(donnees)
				appliquerEtats(donnees)
				majPanneau(donnees)
			elseif info.t and TYPES_BATIMENTS[info.t] then
				donnees.etat = "possede"
				donnees.proprietaire = joueur
				donnees.typeIndex = info.t
				donnees.niveau = math.clamp(info.n or 1, 1, NIVEAU_MAX)
				donnees.investi = info.i or TYPES_BATIMENTS[info.t].prix
				donnees.loyer = 0
				creerBatiment(donnees)
				-- v8 : production et boutique d'avion restorees
				if donnees.typeIndex == 9 or donnees.typeIndex == 30 or donnees.typeIndex == 34 or donnees.typeIndex == 35 then
					creerPromptVente(donnees)
				end
				if donnees.typeIndex == 31 then
					creerBoutiqueAvion(donnees)
				end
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
	local donnees = {argent = ARGENT_DEPART, depot = 0, dette = 0, assurance = false, codes = {}, reincarnations = 0, sauvegarde = nil,
		-- v4 : statistiques, journal d'activite et historique de revente
		stats = {}, journal = {}, historiqueVentes = {}, coffres = {}, parcour = {},
		-- v5 : tutoriel de depart
		tutoriel = {etape = 0, fait = false},
		-- v7 : contrats immobiliers
		contrats = {numero = 0, progression = 0, fini = false, reclame = false, termine = false},
		-- v8 : portefeuille de la bourse immobiliere
		bourse = {},
		-- v9 : entreprises possedees et peche
		entreprises = {},
		peche = {dernier = 0, total = 0, record = 0},
		-- v11 : agents immobiliers et objectifs de progression
		agents = {},
		objectifs = {},
		-- v12 : records de course et achats du marche noir
		course = {meilleur = 0, courses = 0},
		marcheNoir = {}}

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
			donnees.stats = resultat.stats or {}
			donnees.journal = resultat.journal or {}
			donnees.historiqueVentes = resultat.historiqueVentes or {}
			donnees.coffres = resultat.coffres or {}
			donnees.parcour = resultat.parcour or {}
			donnees.tutoriel = resultat.tutoriel or {etape = 0, fait = false}
			-- v7 : contrats immobiliers
			donnees.contrats = resultat.contrats or {numero = 0, progression = 0, fini = false, reclame = false, termine = false}
			-- v8 : portefeuille de la bourse
			donnees.bourse = resultat.bourse or {}
			-- v9 : entreprises et peche
			donnees.entreprises = resultat.entreprises or {}
			donnees.peche = resultat.peche or {dernier = 0, total = 0, record = 0}
			-- v11 : agents immobiliers et objectifs
			donnees.agents = resultat.agents or {}
			donnees.objectifs = resultat.objectifs or {}
			-- v12 : records de course et marche noir
			donnees.course = resultat.course or {meilleur = 0, courses = 0}
			donnees.marcheNoir = resultat.marcheNoir or {}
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

	-- v5 : message de tutoriel au depart
	if donnees.tutoriel and not donnees.tutoriel.fait then
		task.delay(5, function()
			if obtenirDonnees(joueur) then
				notifier(joueur, "BIENVENUE ! Va sur un socle GRIS du Quartier Populaire (cote nord) et appuie sur E pour acheter ta premiere Maison (1 000 $).", true)
			end
		end)
	end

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
			-- v3 : personnalisation et amenagements
			if donnees.couleur then
				info.c = tostring(donnees.couleur.R) .. "," .. tostring(donnees.couleur.G) .. "," .. tostring(donnees.couleur.B)
			end
			if donnees.skin then
				info.sk = donnees.skin
			end
			if donnees.nomCustom then
				info.nm = donnees.nomCustom
			end
			if donnees.panneauAd then
				info.ad = donnees.panneauAd
			end
			if donnees.addons then
				for cle, valeur in pairs(donnees.addons) do
					if valeur then
						info[cle] = true
					end
				end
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
			-- v4 : statistiques, journal, historique de revente, coffres, parkour
			stats = d.stats or {},
			journal = d.journal or {},
			historiqueVentes = d.historiqueVentes or {},
			coffres = d.coffres or {},
			parcour = d.parcour or {},
			tutoriel = d.tutoriel or {etape = 0, fait = false},
			-- v7 : contrats immobiliers
			contrats = d.contrats or {numero = 0, progression = 0, fini = false, reclame = false, termine = false},
			-- v8 : portefeuille de la bourse
			bourse = d.bourse or {},
			-- v9 : entreprises et peche
			entreprises = d.entreprises or {},
			peche = d.peche or {dernier = 0, total = 0, record = 0},
			-- v11 : agents immobiliers et objectifs
			agents = d.agents or {},
			objectifs = d.objectifs or {},
			-- v12 : records de course et marche noir
			course = d.course or {meilleur = 0, courses = 0},
			marcheNoir = d.marcheNoir or {},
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
	-- v8 : code admin secret (respecte les majuscules/minuscules de la saisie brute)
	local saisieBrute = tostring(codeSaisi or ""):gsub("%s+", "")
	if saisieBrute == "*Mmmmm@19Lllll@14" or code == "*MMMMM@19LLLLL@14" then
		if not isAdmin(joueur) then
			joueur:SetAttribute("Admin", true)
			notifier(joueur, "CODE ADMIN ACTIF ! Le panneau Admin apparait a gauche.", true)
			if enregistrerJournal then
				enregistrerJournal(joueur, "Code admin active")
			end
		else
			notifier(joueur, "Ton code admin est deja actif !", true)
		end
		return {ok = true, message = "Bienvenue, admin !"}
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
	if d.reincarnations == 1 then
		notifier(joueur, "ILE DE LUXE DEBLOQUEE : de nouvelles parcelles 2M$ a 25M$ t'attendent au large ! (teleporteur sur le port)", true)
	end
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

-- ============================================================ v3 : evenements, progression, personnalisation

-- ---------- Catalogues
PETS = {
	{nom = "chien", label = "Chien de garde", prix = 50000, bonus = "+5 % de loyer"},
	{nom = "hibou", label = "Hibou comptable", prix = 200000, bonus = "+12 % de loyer"},
}
MONTURES = {
	{nom = "velo", label = "Velo", prix = 10000, vitesse = 22},
	{nom = "scooter", label = "Scooter", prix = 75000, vitesse = 28},
}
TENUES = {
	{nom = "doree", label = "Tenue doree", prix = 100000, couleur = Color3.fromRGB(255, 215, 0)},
	{nom = "emeraude", label = "Tenue emeraude", prix = 100000, couleur = Color3.fromRGB(60, 220, 130)},
	{nom = "rubis", label = "Tenue rubis", prix = 100000, couleur = Color3.fromRGB(230, 50, 90)},
}
STYLES_VOITURE = {
	{nom = "sportive", label = "Sportive rouge", prix = 30000, couleur = Color3.fromRGB(200, 40, 40), vitesse = 40},
	{nom = "limousine", label = "Limousine noire", prix = 60000, couleur = Color3.fromRGB(30, 30, 35), vitesse = 32},
	{nom = "electrique", label = "Electrique bleue", prix = 45000, couleur = Color3.fromRGB(60, 160, 240), vitesse = 36},
}
TITRES = {
	{seuil = 0, nom = "Proprietaire"},
	{seuil = 500000, nom = "Magnat"},
	{seuil = 5000000, nom = "Baron de l'immobilier"},
	{seuil = 20000000, nom = "Empereur Immobilier"},
}
PALIERS_RICHESSE = {
	{montant = 1000000, texte = "1M $"},
	{montant = 10000000, texte = "10M $"},
	{montant = 50000000, texte = "50M $"},
	{montant = 100000000, texte = "100M $"},
}
TROPHEES = {
	{cle = "premiersPas", nom = "Premiers pas", desc = "Posseder ton premier batiment"},
	{cle = "portefeuille10", nom = "Grand portefeuille", desc = "Posseder 10 batiments"},
	{cle = "millionnaire", nom = "Millionnaire", desc = "Atteindre 1M $"},
	{cle = "multiMillionnaire", nom = "Multi-millionnaire", desc = "Atteindre 10M $"},
	{cle = "gratteCiel", nom = "Touche au ciel", desc = "Posseder un gratte-ciel"},
	{cle = "megapole", nom = "Empire urbain", desc = "Posseder une Megapole"},
	{cle = "perfectionniste", nom = "Perfectionniste", desc = "Un batiment au niveau 5"},
	{cle = "nouveauDepart", nom = "Nouveau depart", desc = "Se reincarner une fois"},
	{cle = "amoureuxAnimaux", nom = "Amoureux des animaux", desc = "Adopter un pet"},
	{cle = "stadeSamedi", nom = "Ambiance de match", desc = "Collecter le stade un Samedi"},
}
QUETES_MODELES = {
	{type = "collecter", objectif = 5, texte = "Collecte 5 loyers", recompense = 15000},
	{type = "acheter", objectif = 2, texte = "Achete 2 batiments", recompense = 25000},
	{type = "collecter", objectif = 15, texte = "Collecte 15 loyers", recompense = 30000},
}
PRIX_MYSTERYBOX = 50000
PRIX_BOOST = 20000
PRIX_JARDIN = 15000
PRIX_PISCINE = 30000
PRIX_VIP = 250000
PRIX_DECO = 10000
PRIX_HELICO = 500000
DUREE_BOOST = 600

-- ---------- Helpers v3
local function attribuerBadge(joueur, cle)
	-- Les vrais badges Roblox doivent etre crees sur la page du jeu ; les ids
	-- ci-dessous sont actives des que tu les crees (remplace 0 par l'id du badge).
	local BADGE_IDS = {}
	local id = BADGE_IDS[cle]
	if not id or id == 0 then
		return
	end
	pcall(function()
		if not joueur:HasBadge(id) then
			BadgeService:AwardBadge(joueur.UserId, id)
		end
	end)
end

local function filtrerTexte(joueur, texte)
	texte = tostring(texte or ""):sub(1, 40)
	if texte == "" then
		return ""
	end
	local ok, resultat = pcall(function()
		local filtre = TextService:FilterStringAsync(texte, joueur.UserId)
		return filtre:GetNonChatStringForBroadcastAsync()
	end)
	if ok and resultat then
		return resultat
	end
	return texte:gsub("[%c<>]", "")
end

local function calculerNiveau(xp)
	return math.floor(math.sqrt((xp or 0) / 60)) + 1
end

local function titrePour(richesse)
	local titre = TITRES[1].nom
	for _, t in ipairs(TITRES) do
		if richesse >= t.seuil then
			titre = t.nom
		end
	end
	return titre
end

local function richesseJoueur(d)
	return (d.argent or 0) + (d.depot or 0) - (d.dette or 0)
end

local function compteBatiments(donneesJoueur, userId)
	local total = 0
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire and donnees.proprietaire.UserId == userId then
			total = total + 1
		end
	end
	return total
end

local function aTypeBatiment(donneesJoueur, userId, typeRecherche, niveauMin)
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire and donnees.proprietaire.UserId == userId then
			if donnees.typeIndex == typeRecherche and (donnees.niveau or 1) >= (niveauMin or 1) then
				return true
			end
		end
	end
	return false
end

gagnerXP = function(joueur, montant)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	local ancien = calculerNiveau(d.xp or 0)
	d.xp = (d.xp or 0) + montant
	local nouveau = calculerNiveau(d.xp)
	local stats = joueur:FindFirstChild("leaderstats")
	local valeurNiveau = stats and stats:FindFirstChild("Niveau")
	if valeurNiveau then
		valeurNiveau.Value = nouveau
	end
	if nouveau > ancien then
		d.points = (d.points or 0) + (nouveau - ancien)
		notifier(joueur, "NIVEAU " .. nouveau .. " ! +1 point de competence (panneau Progression).", true)
		RemoteEffet:FireClient(joueur, "confettis")
		attribuerBadge(joueur, "niveau" .. nouveau)
	end
end

verifierTrophees = function(joueur)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	d.trophees = d.trophees or {}
	local conditions = {
		premiersPas = compteBatiments(d, joueur.UserId) >= 1,
		portefeuille10 = compteBatiments(d, joueur.UserId) >= 10,
		millionnaire = richesseJoueur(d) >= 1000000,
		multiMillionnaire = richesseJoueur(d) >= 10000000,
		gratteCiel = aTypeBatiment(d, joueur.UserId, 7),
		megapole = aTypeBatiment(d, joueur.UserId, 8),
		perfectionniste = aTypeBatiment(d, joueur.UserId, 0, NIVEAU_MAX) or (function()
			for _, donnees in ipairs(parcelles) do
				if donnees.etat == "possede" and donnees.proprietaire and donnees.proprietaire.UserId == joueur.UserId and (donnees.niveau or 1) >= NIVEAU_MAX then
					return true
				end
			end
			return false
		end)(),
		nouveauDepart = (d.reincarnations or 0) >= 1,
		amoureuxAnimaux = d.pet ~= nil,
		stadeSamedi = d.stadeSamediFait == true,
	}
	for _, trophee in ipairs(TROPHEES) do
		if not d.trophees[trophee.cle] and conditions[trophee.cle] then
			d.trophees[trophee.cle] = true
			notifier(joueur, "TROPHEE DEBLOQUE : " .. trophee.nom .. " (" .. trophee.desc .. ") !", true)
			RemoteEffet:FireClient(joueur, "confettis")
			attribuerBadge(joueur, trophee.cle)
		end
	end
end

tauxReventeActuel = function(joueur)
	local taux = TAUX_REVENTE
	local d = obtenirDonnees(joueur)
	if d then
		taux = taux + 0.10 * ((d.competences and d.competences.revente) or 0)
	end
	if etatMonde.evenement and etatMonde.evenement.type == "effondrement" and os.clock() < etatMonde.evenement.expire then
		taux = 0.3 -- effondrement du marche : les prix de revente s'ecroulent
	end
	return math.min(taux, 1)
end

-- ---------- Personnalisation visuelle des batiments
local SAISONS = {
	[12] = "noel",
	[10] = "halloween",
}

local saisonActuelle = SAISONS[tonumber(os.date("*t").month)] or nil

local function appliquerSaison()
	local mois = tonumber(os.date("*t").month)
	saisonActuelle = SAISONS[mois] or nil
	if saisonActuelle == "noel" then
		Lighting.Ambient = Color3.fromRGB(90, 100, 130)
		Lighting.OutdoorAmbient = Color3.fromRGB(120, 130, 160)
		-- Sapin de Noel place principale
		local sapin = Instance.new("Model")
		sapin.Name = "SapinNoel"
		local tronc = Instance.new("Part")
		tronc.Anchored = true
		tronc.Size = Vector3.new(2, 5, 2)
		tronc.CFrame = CFrame.new(0, 3, -150)
		tronc.Color = Color3.fromRGB(100, 70, 40)
		tronc.Parent = sapin
		for etage = 1, 4 do
			local cone = Instance.new("Part")
			cone.Anchored = true
			cone.Shape = Enum.PartType.Ball
			cone.Size = Vector3.new(14 - etage * 3, 4, 14 - etage * 3)
			cone.CFrame = CFrame.new(0, 5 + etage * 3, -150)
			cone.Color = Color3.fromRGB(40, 120, 60)
			cone.Material = Enum.Material.Grass
			cone.Parent = sapin
		end
		local etoile = Instance.new("Part")
		etoile.Anchored = true
		etoile.Shape = Enum.PartType.Ball
		etoile.Size = Vector3.new(2, 2, 2)
		etoile.CFrame = CFrame.new(0, 18, -150)
		etoile.Color = Color3.fromRGB(255, 220, 80)
		etoile.Material = Enum.Material.Neon
		etoile.Parent = sapin
		sapin.Parent = ville
		-- Boules de neige decoratives flottantes
		for i = 1, 40 do
			local flocon = Instance.new("Part")
			flocon.Anchored = true
			flocon.CanCollide = false
			flocon.Shape = Enum.PartType.Ball
			flocon.Size = Vector3.new(0.6, 0.6, 0.6)
			flocon.Color = Color3.fromRGB(255, 255, 255)
			flocon.Material = Enum.Material.SmoothPlastic
			flocon.CFrame = CFrame.new(math.random(-160, 160), math.random(20, 80), math.random(-160, 160))
			flocon.Name = "FloconDecor"
			flocon.Parent = workspace
		end
		for _, joueur in ipairs(Players:GetPlayers()) do
			notifier(joueur, "Joyeux Noel ! La ville est enneigee et decoree.", true)
		end
	elseif saisonActuelle == "halloween" then
		Lighting.Ambient = Color3.fromRGB(70, 40, 90)
		Lighting.OutdoorAmbient = Color3.fromRGB(90, 50, 110)
		Lighting.ClockTime = 19
		for i = 1, 10 do
			local citrouille = Instance.new("Part")
			citrouille.Anchored = true
			citrouille.Shape = Enum.PartType.Ball
			citrouille.Size = Vector3.new(2.4, 2.4, 2.4)
			citrouille.Color = Color3.fromRGB(240, 130, 30)
			citrouille.Material = Enum.Material.SmoothPlastic
			citrouille.CFrame = CFrame.new(math.random(-140, 140), 1.6, math.random(-140, 140))
			citrouille.Name = "Citrouille"
			citrouille.Parent = ville
		end
	end
end
task.spawn(function()
	task.wait(2)
	appliquerSaison()
end)

local SKINS = {
	Classique = {materiau = Enum.Material.Brick, teinte = 0.9, fenetres = Color3.fromRGB(255, 220, 140)},
	Moderne = {materiau = Enum.Material.SmoothPlastic, teinte = 1.15, fenetres = Color3.fromRGB(200, 230, 255)},
	Futuriste = {materiau = Enum.Material.Neon, teinte = 1.3, fenetres = Color3.fromRGB(120, 255, 230)},
}

appliquerPersonnalisation = function(donnees)
	local modele = donnees.batiment
	if not modele then
		return
	end
	local corps = modele:FindFirstChild("Corps")
	local fenetres = modele:FindFirstChild("Fenetres")

	-- Couleur personnalisée
	if donnees.couleur and corps then
		corps.Color = donnees.couleur
	end
	-- Skin (materiau + teinte)
	if donnees.skin and SKINS[donnees.skin] and corps then
		local skin = SKINS[donnees.skin]
		corps.Material = skin.materiau
		if not donnees.couleur then
			local base = defParcelle(donnees)
			if base then
				corps.Color = Color3.new(
					math.clamp(base.couleur.R * skin.teinte, 0, 1),
					math.clamp(base.couleur.G * skin.teinte, 0, 1),
					math.clamp(base.couleur.B * skin.teinte, 0, 1))
			end
		end
		if fenetres then
			fenetres.Color = skin.fenetres
		end
	end

	-- Nettoie les anciens elements personnalises
	for _, enfant in ipairs(modele:GetChildren()) do
		if enfant.Name:sub(1, 6) == "Perso_" then
			enfant:Destroy()
		end
	end
	local position = donnees.position
	local t = defParcelle(donnees)
	local hauteur = t and ((t.hauteur or 10) * (1 + ((donnees.niveau or 1) - 1) * 0.15)) or 12

	-- Nom personnalisé (visible par tous)
	if donnees.nomCustom and corps then
		local gui = Instance.new("BillboardGui")
		gui.Name = "Perso_Nom"
		gui.Size = UDim2.new(0, 160, 0, 28)
		gui.StudsOffsetWorldSpace = Vector3.new(0, hauteur + 4, 0)
		gui.Adornee = corps
		gui.Parent = corps
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(120, 220, 255)
		label.TextSize = 14
		label.Font = Enum.Font.GothamBold
		label.Text = donnees.nomCustom
		label.TextScaled = true
		label.Parent = gui
	end

	-- Panneau publicitaire personnalisé
	if donnees.panneauAd and donnees.panneauAd ~= "" then
		local panneau = Instance.new("Part")
		panneau.Name = "Perso_Panneau"
		panneau.Anchored = true
		panneau.Size = Vector3.new(8, 4, 0.6)
		panneau.CFrame = CFrame.new(position + Vector3.new(0, hauteur + 4, 0))
		panneau.Color = Color3.fromRGB(40, 44, 56)
		panneau.Parent = modele
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.CanvasSize = Vector2.new(400, 200)
		gui.Parent = panneau
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundColor3 = Color3.fromRGB(255, 240, 200)
		label.TextColor3 = Color3.fromRGB(40, 44, 56)
		label.TextSize = 16
		label.Font = Enum.Font.GothamBold
		label.TextWrapped = true
		label.Text = donnees.panneauAd
		label.Parent = gui
	end

	-- Amenagements exterieurs
	local addons = donnees.addons or {}
	if addons.jardin then
		local jardin = Instance.new("Part")
		jardin.Name = "Perso_Jardin"
		jardin.Anchored = true
		jardin.Size = Vector3.new(10, 0.4, 6)
		jardin.CFrame = CFrame.new(position + Vector3.new(11, 1.1, 9))
		jardin.Color = Color3.fromRGB(80, 170, 80)
		jardin.Material = Enum.Material.Grass
		jardin.Parent = modele
	end
	if addons.piscine then
		local piscine = Instance.new("Part")
		piscine.Name = "Perso_Piscine"
		piscine.Anchored = true
		piscine.Size = Vector3.new(8, 0.5, 5)
		piscine.CFrame = CFrame.new(position + Vector3.new(-11, 1.15, 9))
		piscine.Color = Color3.fromRGB(60, 160, 230)
		piscine.Material = Enum.Material.Glass
		piscine.Parent = modele
	end
	if addons.vip then
		local salon = Instance.new("Part")
		salon.Name = "Perso_VIP"
		salon.Anchored = true
		salon.Size = Vector3.new(10, 6, 8)
		salon.CFrame = CFrame.new(position + Vector3.new(0, hauteur + 3.5, 0))
		salon.Color = Color3.fromRGB(200, 170, 255)
		salon.Material = Enum.Material.Glass
		salon.Transparency = 0.55
		salon.Parent = modele
		local etiquete = Instance.new("BillboardGui")
		etiquete.Name = "Perso_VIPLabel"
		etiquete.Size = UDim2.new(0, 90, 0, 22)
		etiquete.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
		etiquete.Adornee = salon
		etiquete.Parent = salon
		local texte = Instance.new("TextLabel")
		texte.Size = UDim2.new(1, 0, 1, 0)
		texte.BackgroundTransparency = 1
		texte.TextColor3 = Color3.fromRGB(220, 180, 255)
		texte.TextSize = 13
		texte.Font = Enum.Font.GothamBold
		texte.Text = "Salon VIP"
		texte.Parent = etiquete
	end
	if addons.deco then
		local deco = Instance.new("Part")
		deco.Name = "Perso_Deco"
		deco.Anchored = true
		deco.CanCollide = false
		deco.Shape = Enum.PartType.Ball
		if saisonActuelle == "noel" then
			deco.Size = Vector3.new(3, 1.5, 3)
			deco.Color = Color3.fromRGB(255, 255, 255)
			deco.Material = Enum.Material.Snow
		elseif saisonActuelle == "halloween" then
			deco.Size = Vector3.new(2, 2, 2)
			deco.Color = Color3.fromRGB(240, 130, 30)
		else
			deco.Size = Vector3.new(2, 2, 2)
			deco.Color = Color3.fromRGB(255, 100, 100)
		end
		deco.CFrame = CFrame.new(position + Vector3.new(0, hauteur + 2, 0))
		deco.Parent = modele
	end

	-- Helicoptere personnel sur le toit du plus grand batiment
	if donnees.helicoAffichee and donnees.batiment then
		local heli = Instance.new("Model")
		heli.Name = "Perso_Helico"
		local corpsHeli = Instance.new("Part")
		corpsHeli.Anchored = true
		corpsHeli.Size = Vector3.new(7, 2.5, 3)
		corpsHeli.Color = Color3.fromRGB(50, 60, 80)
		corpsHeli.Material = Enum.Material.Metal
		corpsHeli.CFrame = CFrame.new(position + Vector3.new(0, hauteur + 3, 0))
		corpsHeli.Parent = heli
		local rotor = Instance.new("Part")
		rotor.Name = "Rotor"
		rotor.Anchored = true
		rotor.CanCollide = false
		rotor.Size = Vector3.new(10, 0.2, 0.6)
		rotor.Color = Color3.fromRGB(30, 30, 30)
		rotor.CFrame = corpsHeli.CFrame * CFrame.new(0, 1.6, 0)
		rotor.Parent = heli
		heli.Parent = ville
		local rotation = rotor
		task.spawn(function()
			while rotation.Parent do
				rotation.CFrame = rotation.CFrame * CFrame.Angles(0, 0.35, 0)
				task.wait(0.03)
			end
		end)
	end
end

-- ---------- Incendie avec extincteur manuel (feature 21)
declencherIncendie = function(donnees)
	local proprietaire = donnees.proprietaire
	if not proprietaire or not donnees.batiment then
		return
	end
	local t = defParcelle(donnees)
	local corps = donnees.batiment:FindFirstChild("Corps")
	if not corps then
		return
	end
	local feu = Instance.new("Part")
	feu.Name = "Perso_Incendie"
	feu.Anchored = true
	feu.CanCollide = false
	feu.Size = Vector3.new(5, 6, 5)
	feu.Color = Color3.fromRGB(255, 120, 40)
	feu.Material = Enum.Material.Neon
	feu.Transparency = 0.3
	feu.CFrame = corps.CFrame * CFrame.new(0, corps.Size.Y / 3, 0)
	feu.Parent = donnees.batiment
	local particules = Instance.new("Fire")
	particules.Size = 8
	particules.Heat = 15
	particules.Parent = feu
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptExtincteur"
	prompt.ObjectText = "INCENDIE !"
	prompt.ActionText = "Eteindre (extincteur)"
	prompt.KeyboardKeyCode = Enum.KeyCode.R
	prompt.HoldDuration = 1
	prompt.MaxActivationDistance = 25
	prompt.RequiresLineOfSight = false
	prompt.Parent = feu
	notifier(proprietaire, "INCENDIE dans ton " .. t.nom .. " ! Cours l'eteindre (maintiens R) dans les 20 s, ou il perd un niveau !", false)
	-- v4 : les pompiers arrivent avec leur camion et sa sirene (feature 58)
	if lancerUrgence then
		task.spawn(lancerUrgence, donnees, "pompiers")
	end
	local eteint = false
	prompt.Triggered:Connect(function(joueur)
		if eteint then
			return
		end
		eteint = true
		feu:Destroy()
		notifier(joueur, "Feu eteint avec l'extincteur ! " .. t.nom .. " est sauve !", true)
		gagnerXP(joueur, 20)
		if joueur == proprietaire then
			verifierTrophees(joueur)
		end
	end)
	task.delay(20, function()
		if eteint then
			return
		end
		if feu.Parent then
			feu:Destroy()
		end
		local dProprietaire = obtenirDonnees(proprietaire)
		if not dProprietaire or donnees.etat ~= "possede" then
			return
		end
		if donnees.niveau > 1 then
			donnees.niveau = donnees.niveau - 1
			creerBatiment(donnees)
			appliquerEtats(donnees)
			majPanneau(donnees)
			notifier(proprietaire, "L'incendie s'est propage... " .. t.nom .. " descend au niveau " .. donnees.niveau .. ".", false)
		else
			libererParcelle(donnees)
			notifier(proprietaire, "L'incendie a detruit ton batiment... (Pense a l'assurance, a une caserne ou a l'extincteur !)", false)
		end
	end)
end

-- ---------- Evenements aleatoires du monde (features 22 a 26)
task.spawn(function()
	while true do
		task.wait(90)
		local de = math.random(100)
		if de <= 12 then
			-- Vague de touristes (feature 24)
			etatMonde.evenement = {type = "touristes", expire = os.clock() + 300}
			for _, joueur in ipairs(Players:GetPlayers()) do
				notifier(joueur, "VAGUE DE TOURISTES ! Les loyers sont x3 pendant 5 minutes !", true)
			end
		elseif de <= 22 then
			-- Manifestation (feature 23)
			local ligne = math.random(4)
			etatMonde.manifestation = {ligne = ligne, expire = os.clock() + 120}
			for _, joueur in ipairs(Players:GetPlayers()) do
				notifier(joueur, "MANIFESTATION dans le quartier " .. ligne .. " : collecte bloquee pendant 2 minutes !", false)
			end
			task.delay(125, function()
				if etatMonde.manifestation then
					etatMonde.manifestation = nil
				end
			end)
		elseif de <= 30 then
			-- Tremblement de terre (feature 22) + ambulances (v4, feature 58)
			RemoteEffet:FireAllClients("seisme")
			local touches = 0
			for _, donnees in ipairs(parcelles) do
				if touches >= 3 then
					break
				end
				if donnees.etat == "possede" and donnees.proprietaire and math.random() < 0.25 then
					if donnees.niveau > 1 then
						donnees.niveau = donnees.niveau - 1
						creerBatiment(donnees)
						appliquerEtats(donnees)
						majPanneau(donnees)
						notifier(donnees.proprietaire, "TREMBLEMENT DE TERRE ! Ton " .. defParcelle(donnees).nom .. " descend au niveau " .. donnees.niveau .. ".", false)
					end
					touches = touches + 1
					if lancerUrgence then
						task.spawn(lancerUrgence, donnees, "ambulance")
					end
				end
			end
			for _, joueur in ipairs(Players:GetPlayers()) do
				notifier(joueur, "TREMBLEMENT DE TERRE ! La ville tremble...", false)
			end
		elseif de <= 38 then
			-- Effondrement du marche (feature 25)
			etatMonde.evenement = {type = "effondrement", expire = os.clock() + 180}
			for _, joueur in ipairs(Players:GetPlayers()) do
				notifier(joueur, "EFFONDREMENT DU MARCHE ! Les prix de revente s'ecroulent pendant 3 minutes !", false)
			end
		elseif de <= 50 then
			-- Celebrite qui emmenage (feature 26)
			local possedees = {}
			for _, donnees in ipairs(parcelles) do
				if donnees.etat == "possede" then
					table.insert(possedees, donnees)
				end
			end
			if #possedees > 0 then
				local elue = possedees[math.random(#possedees)]
				etatMonde.celebrite = {centre = elue.index, expire = os.clock() + 300}
				for _, joueur in ipairs(Players:GetPlayers()) do
					notifier(joueur, "Une CELEBRITE emmenage pres de la parcelle " .. elue.index .. " ! Le quartier gagne +50 % de loyers (5 min) !", true)
				end
				task.delay(305, function()
					if etatMonde.celebrite then
						etatMonde.celebrite = nil
					end
				end)
			end
		end
	end
end)

-- ---------- Pets qui suivent les joueurs (feature 35)
task.spawn(function()
	while true do
		task.wait(0.15)
		for userId, d in pairs(donneesJoueurs) do
			if d.pet then
				local joueur = Players:GetPlayerByUserId(userId)
				local perso = joueur and joueur.Character
				local racine = perso and perso:FindFirstChild("HumanoidRootPart")
				if racine then
					local nomModele = "Pet_" .. userId
					local modele = workspace:FindFirstChild(nomModele)
					if not modele then
						modele = Instance.new("Model")
						modele.Name = nomModele
						local corps = Instance.new("Part")
						corps.Anchored = true
						corps.Size = d.pet == "chien" and Vector3.new(2, 1.6, 3) or Vector3.new(1.6, 1.8, 1.4)
						corps.Color = d.pet == "chien" and Color3.fromRGB(140, 95, 60) or Color3.fromRGB(235, 235, 245)
						corps.Material = Enum.Material.SmoothPlastic
						corps.CFrame = racine.CFrame * CFrame.new(2.5, -2, 2)
						corps.Parent = modele
						if d.pet == "hibou" then
							for _, cote in ipairs({-0.4, 0.4}) do
								local oeil = Instance.new("Part")
								oeil.Anchored = true
								oeil.Shape = Enum.PartType.Ball
								oeil.Size = Vector3.new(0.45, 0.45, 0.45)
								oeil.Color = Color3.fromRGB(20, 20, 20)
								oeil.CFrame = corps.CFrame * CFrame.new(cote, 0.4, -0.6)
								oeil.Parent = modele
							end
						end
						modele.Parent = workspace
					end
					local corps = modele:FindFirstChildWhichIsA("Part")
					if corps then
						local cible = racine.CFrame * CFrame.new(2.5, -2, 2.5)
						corps.CFrame = corps.CFrame:Lerp(cible, 0.18)
					end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(joueur)
	local modele = workspace:FindFirstChild("Pet_" .. joueur.UserId)
	if modele then
		modele:Destroy()
	end
end)

-- ---------- Paliers de richesse avec celebrations (feature 40)
task.spawn(function()
	while true do
		task.wait(5)
		for userId, d in pairs(donneesJoueurs) do
			local joueur = Players:GetPlayerByUserId(userId)
			if joueur then
				local richesse = richesseJoueur(d)
				for _, palier in ipairs(PALIERS_RICHESSE) do
					if richesse >= palier.montant and not (d.paliers or {})[palier.texte] then
						d.paliers = d.paliers or {}
						d.paliers[palier.texte] = true
						notifier(joueur, "PALIER ATTEINT : " .. palier.texte .. " de richesse ! La ville te felicite !", true)
						RemoteEffet:FireAllClients("feuartifice")
						verifierTrophees(joueur)
					end
				end
			end
		end
	end
end)

-- ---------- Quete quotidienne + roulette de connexion (features 29 et 30)
initialiserProgression = function(joueur, d)
	local aujourdhui = os.date("%j")
	local hier = tostring(tonumber(aujourdhui) - 1)

	-- Roulette quotidienne de connexion (feature 30)
	d.roulette = d.roulette or {dernier = "", streak = 0}
	if d.roulette.dernier ~= aujourdhui then
		if d.roulette.dernier == hier then
			d.roulette.streak = (d.roulette.streak or 0) + 1
		else
			d.roulette.streak = 1
		end
		d.roulette.dernier = aujourdhui
		local gain = 2500 * math.min(d.roulette.streak, 7)
		d.argent = (d.argent or 0) + gain
		definirArgent(joueur, d.argent)
		notifier(joueur, "ROULETTE QUOTIDIENNE : jour " .. d.roulette.streak .. " de streak ! +" .. formatMontant(gain) .. " $ !", true)
	end

	-- Quete quotidienne (feature 29)
	if not d.quete or d.quete.jour ~= aujourdhui then
		local modele = QUETES_MODELES[((tonumber(aujourdhui) - 1) % #QUETES_MODELES) + 1]
		d.quete = {jour = aujourdhui, type = modele.type, objectif = modele.objectif, texte = modele.texte, recompense = modele.recompense, progression = 0, faite = false}
		notifier(joueur, "Quete du jour : " .. modele.texte .. " (recompense " .. formatMontant(modele.recompense) .. " $). Panneau Progression.", true)
	end

	-- Reapplique monture et tenue a chaque respawn
	local function habiller(perso)
		if d.monture then
			for _, m in ipairs(MONTURES) do
				if m.nom == d.monture then
					local humain = perso:WaitForChild("Humanoid", 5)
					if humain then
						humain.WalkSpeed = m.vitesse
					end
				end
			end
		end
		if d.tenue then
			for _, t in ipairs(TENUES) do
				if t.nom == d.tenue then
					local surbrillance = Instance.new("Highlight")
					surbrillance.Name = "TenueDoree"
					surbrillance.FillColor = t.couleur
					surbrillance.FillTransparency = 0.65
					surbrillance.OutlineColor = t.couleur
					surbrillance.Parent = perso
				end
			end
		end
	end
	local perso = joueur.Character
	if perso then
		task.spawn(habiller, perso)
	end
	joueur.CharacterAdded:Connect(function(nouveauPerso)
		task.spawn(habiller, nouveauPerso)
	end)

	verifierTrophees(joueur)
end

-- ---------- Voiture personnelle conduisible (feature 50)
local voitureCache = {}
local function creerVoiture(joueur, style)
	local ancienne = voitureCache[joueur.UserId]
	if ancienne and ancienne.Parent then
		ancienne:Destroy()
	end
	local modele = Instance.new("Model")
	modele.Name = "Voiture_" .. joueur.UserId
	local base = Instance.new("Part")
	base.Name = "Base"
	base.Size = Vector3.new(4, 1, 8)
	base.Color = style.couleur
	base.Material = Enum.Material.SmoothPlastic
	base.TopSurface = Enum.SurfaceType.Smooth
	local positionDepart = Vector3.new(-30, 2, 140)
	base.CFrame = CFrame.new(positionDepart)
	base.Parent = modele
	local cabine = Instance.new("Part")
	cabine.Size = Vector3.new(3.4, 1.4, 4)
	cabine.Color = style.couleur
	cabine.Material = Enum.Material.Glass
	cabine.Transparency = 0.35
	cabine.CFrame = base.CFrame * CFrame.new(0, 1.2, -0.5)
	cabine.Parent = modele
	local soudure = Instance.new("WeldConstraint")
	soudure.Part0 = base
	soudure.Part1 = cabine
	soudure.Parent = base
	local siege = Instance.new("VehicleSeat")
	siege.Size = Vector3.new(2.6, 0.5, 2)
	siege.Color = Color3.fromRGB(35, 35, 40)
	siege.CFrame = base.CFrame * CFrame.new(0, 0.75, 0.5)
	siege.MaxSpeed = style.vitesse
	siege.Torque = 8
	siege.Parent = modele
	local soudureSiege = Instance.new("WeldConstraint")
	soudureSiege.Part0 = base
	soudureSiege.Part1 = siege
	soudureSiege.Parent = base
	modele.PrimaryPart = base
	for _, part in ipairs(modele:GetChildren()) do
		if part:IsA("Part") or part:IsA("VehicleSeat") then
			part.CanCollide = true
		end
	end
	modele.Parent = workspace
	voitureCache[joueur.UserId] = modele
	return modele
end

-- ---------- Reponses des remotes v3
RemoteProgression.OnServerInvoke = function(joueur, action, argument)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	action = tostring(action or "")

	if action == "info" then
		return {
			ok = true,
			xp = d.xp or 0,
			niveau = calculerNiveau(d.xp or 0),
			points = d.points or 0,
			competences = d.competences or {},
			trophees = d.trophees or {},
			tropheesTotal = #TROPHEES,
			pet = d.pet,
			monture = d.monture,
			tenue = d.tenue,
			quete = d.quete,
			rouletteStreak = (d.roulette or {}).streak or 0,
			streakCollecte = (d.streak or {}).nombre or 0,
			titre = titrePour(richesseJoueur(d)),
			-- v4 : statistiques, journal et historique de revente (features 73, 74, 80)
			stats = d.stats or {},
			journal = d.journal or {},
			historiqueVentes = d.historiqueVentes or {},
			-- v5 : tutoriel
			tutoriel = d.tutoriel or {},
			boostRestant = d.boostFin and math.max(0, math.floor(d.boostFin - os.clock())) or 0,
			styleVoiture = d.styleVoiture,
			helico = d.helico or false,
			titres = TITRES,
			pets = PETS,
			montures = MONTURES,
			tenues = TENUES,
			stylesVoiture = STYLES_VOITURE,
		}
	end

	if action == "competence" then
		if (d.points or 0) <= 0 then
			return {ok = false, message = "Tu n'as pas de point de competence ! Monte de niveau."}
		end
		local cle = tostring(argument or "")
		if cle ~= "loyer" and cle ~= "revente" and cle ~= "vitesse" then
			return {ok = false, message = "Competence inconnue."}
		end
		local comp = d.competences or {}
		if cle ~= "vitesse" and (comp[cle] or 0) >= 5 then
			return {ok = false, message = "Cette competence est au maximum (5)."}
		end
		if cle == "vitesse" and (comp.vitesse or 0) >= 4 then
			return {ok = false, message = "Vitesse au maximum (4)."}
		end
		d.points = d.points - 1
		comp[cle] = (comp[cle] or 0) + 1
		d.competences = comp
		if cle == "vitesse" then
			local perso = joueur.Character
			local humain = perso and perso:FindFirstChildOfClass("Humanoid")
			if humain then
				humain.WalkSpeed = 16 + comp.vitesse * 2
			end
		end
		return {ok = true, message = "Competence " .. cle .. " amelioree ! (" .. comp[cle] .. " point(s))"}
	end

	if action == "pet" then
		for _, pet in ipairs(PETS) do
			if pet.nom == argument then
				if d.pet == pet.nom then
					return {ok = false, message = "Tu possedes deja ce pet."}
				end
				if d.argent < pet.prix then
					return {ok = false, message = "Il te faut " .. formatMontant(pet.prix) .. " $ !"}
				end
				definirArgent(joueur, d.argent - pet.prix)
				d.pet = pet.nom
				notifier(joueur, pet.label .. " t'accompagne desormais (" .. pet.bonus .. ") !", true)
				verifierTrophees(joueur)
				return {ok = true, message = pet.label .. " adopte ! " .. pet.bonus}
			end
		end
		return {ok = false, message = "Pet inconnu."}
	end

	if action == "monture" then
		for _, monture in ipairs(MONTURES) do
			if monture.nom == argument then
				if d.argent < monture.prix then
					return {ok = false, message = "Il te faut " .. formatMontant(monture.prix) .. " $ !"}
				end
				definirArgent(joueur, d.argent - monture.prix)
				d.monture = monture.nom
				local perso = joueur.Character
				local humain = perso and perso:FindFirstChildOfClass("Humanoid")
				if humain then
					humain.WalkSpeed = monture.vitesse
				end
				return {ok = true, message = monture.label .. " achete ! Vitesse " .. monture.vitesse .. "."}
			end
		end
		return {ok = false, message = "Monture inconnue."}
	end

	if action == "boost" then
		if d.argent < PRIX_BOOST then
			return {ok = false, message = "Il te faut " .. formatMontant(PRIX_BOOST) .. " $ !"}
		end
		definirArgent(joueur, d.argent - PRIX_BOOST)
		d.boostFin = os.clock() + DUREE_BOOST
		return {ok = true, message = "BOOST x2 loyer actif pendant 10 minutes !"}
	end

	if action == "mysterybox" then
		if d.argent < PRIX_MYSTERYBOX then
			return {ok = false, message = "Il te faut " .. formatMontant(PRIX_MYSTERYBOX) .. " $ !"}
		end
		definirArgent(joueur, d.argent - PRIX_MYSTERYBOX)
		-- Recherche d'une parcelle libre pour offrir un batiment
		local libres = {}
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "libre" and not (etatMonde.enchere and etatMonde.enchere.donnees == donnees) then
				table.insert(libres, donnees)
			end
		end
		if #libres > 0 and math.random() < 0.6 then
			local elue = libres[math.random(#libres)]
			local typeOffert = math.random(1, 6)
			local prix = math.floor(TYPES_BATIMENTS[typeOffert].prix * etatMonde.marche.mult * etatMonde.inflation)
			elue.etat = "possede"
			elue.proprietaire = joueur
			elue.typeIndex = typeOffert
			elue.niveau = 1
			elue.investi = prix
			elue.loyer = 0
			creerBatiment(elue)
			appliquerEtats(elue)
			majPanneau(elue)
			gagnerXP(joueur, 15)
			verifierTrophees(joueur)
			return {ok = true, message = "MYSTERY BOX : tu gagnes un " .. TYPES_BATIMENTS[typeOffert].nom .. " sur la parcelle " .. elue.index .. " !"}
		end
		local gain = math.random(1, 10)
		gain = gain <= 4 and 25000 or (gain <= 8 and 75000 or 250000)
		d.argent = d.argent + gain
		definirArgent(joueur, d.argent)
		return {ok = true, message = "MYSTERY BOX : tu gagnes " .. formatMontant(gain) .. " $ !"}
	end

	if action == "quete" then
		local quete = d.quete
		if not quete then
			return {ok = false, message = "Aucune quete en cours."}
		end
		if quete.faite then
			return {ok = false, message = "Tu as deja reclame la quete du jour !"}
		end
		if (quete.progression or 0) < quete.objectif then
			return {ok = false, message = "Quete pas encore terminee (" .. (quete.progression or 0) .. "/" .. quete.objectif .. ")."}
		end
		quete.faite = true
		d.argent = d.argent + quete.recompense
		definirArgent(joueur, d.argent)
		gagnerXP(joueur, 50)
		return {ok = true, message = "Quete accomplie : +" .. formatMontant(quete.recompense) .. " $ !"}
	end

	return {ok = false, message = "Action inconnue."}
end

RemotePersonnaliser.OnServerInvoke = function(joueur, action, index, argument)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	action = tostring(action or "")

	if action == "liste" then
		local liste = {}
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" and donnees.proprietaire == joueur then
				table.insert(liste, {
					index = donnees.index,
					nom = defParcelle(donnees).nom,
					niveau = donnees.niveau or 1,
					couleur = donnees.couleur,
					skin = donnees.skin,
					nomCustom = donnees.nomCustom,
					panneauAd = donnees.panneauAd,
					addons = donnees.addons or {},
				})
			end
		end
		return {ok = true, batiments = liste, saisons = saisonActuelle}
	end

	-- Certaines actions ne ciblent pas un batiment (tenue, voiture, helicoptere)
	local sansBatiment = {tenue = true, voiture = true, helico = true}
	local donnees = tonumber(index) and parcelles[tonumber(index)]
	if not sansBatiment[action] and (not donnees or donnees.etat ~= "possede" or donnees.proprietaire ~= joueur) then
		return {ok = false, message = "Ce batiment n'est pas a toi (ou parcelle invalide)."}
	end

	if action == "couleur" then
		local r = math.clamp(tonumber(argument) or 0, 0, 255)
		local teinte = Color3.fromHSV(r / 255, 0.75, 0.95)
		donnees.couleur = teinte
		appliquerPersonnalisation(donnees)
		return {ok = true, message = "Batiment repeint !"}
	end

	if action == "nom" then
		donnees.nomCustom = filtrerTexte(joueur, argument)
		if donnees.nomCustom == "" then
			donnees.nomCustom = nil
			appliquerPersonnalisation(donnees)
			return {ok = true, message = "Nom retire."}
		end
		appliquerPersonnalisation(donnees)
		return {ok = true, message = "Batiment nomme : " .. donnees.nomCustom}
	end

	if action == "panneau" then
		donnees.panneauAd = filtrerTexte(joueur, argument)
		if donnees.panneauAd == "" then
			donnees.panneauAd = nil
		end
		appliquerPersonnalisation(donnees)
		return {ok = true, message = donnees.panneauAd and ("Panneau : " .. donnees.panneauAd) or "Panneau retire."}
	end

	if action == "skin" then
		local numero = tonumber(argument) or 1
		local noms = {"Classique", "Moderne", "Futuriste"}
		local skin = noms[math.clamp(numero, 1, 3)]
		if donnees.skin == skin then
			return {ok = false, message = "Ce skin est deja applique."}
		end
		if d.argent < 20000 then
			return {ok = false, message = "Un skin coute 20 000 $ !"}
		end
		definirArgent(joueur, d.argent - 20000)
		donnees.skin = skin
		appliquerPersonnalisation(donnees)
		return {ok = true, message = "Skin " .. skin .. " applique !"}
	end

	if action == "addon" then
		local prixAjout = {jardin = PRIX_JARDIN, piscine = PRIX_PISCINE, vip = PRIX_VIP, deco = PRIX_DECO}
		local labels = {jardin = "Jardin (+8% loyer)", piscine = "Piscine (+15% loyer)", vip = "Condo VIP (+20% loyer, salon prive)", deco = "Decoration saisonniere"}
		local typeAddon = tostring(argument or "")
		if not prixAjout[typeAddon] then
			return {ok = false, message = "Amenagement inconnu."}
		end
		donnees.addons = donnees.addons or {}
		if donnees.addons[typeAddon] then
			return {ok = false, message = "Tu as deja cet amenagement ici."}
		end
		if d.argent < prixAjout[typeAddon] then
			return {ok = false, message = "Il te faut " .. formatMontant(prixAjout[typeAddon]) .. " $ !"}
		end
		definirArgent(joueur, d.argent - prixAjout[typeAddon])
		donnees.addons[typeAddon] = true
		appliquerPersonnalisation(donnees)
		gagnerXP(joueur, 10)
		return {ok = true, message = labels[typeAddon] .. " installe !"}
	end

	if action == "tenue" then
		for _, tenue in ipairs(TENUES) do
			if tenue.nom == argument then
				if d.argent < tenue.prix then
					return {ok = false, message = "Il te faut " .. formatMontant(tenue.prix) .. " $ !"}
				end
				definirArgent(joueur, d.argent - tenue.prix)
				d.tenue = tenue.nom
				local perso = joueur.Character
				if perso and not perso:FindFirstChild("TenueDoree") then
					local surbrillance = Instance.new("Highlight")
					surbrillance.Name = "TenueDoree"
					surbrillance.FillColor = tenue.couleur
					surbrillance.FillTransparency = 0.65
					surbrillance.OutlineColor = tenue.couleur
					surbrillance.Parent = perso
				end
				return {ok = true, message = tenue.label .. " portee avec style !"}
			end
		end
		return {ok = false, message = "Tenue inconnue."}
	end

	if action == "helico" then
		if d.helico then
			return {ok = false, message = "Tu as deja ton helicoptere !"}
		end
		if not (aTypeBatiment(d, joueur.UserId, 7) or aTypeBatiment(d, joueur.UserId, 8)) then
			return {ok = false, message = "Il te faut un gratte-ciel ou une Megapole !"}
		end
		if d.argent < PRIX_HELICO then
			return {ok = false, message = "Il te faut " .. formatMontant(PRIX_HELICO) .. " $ !"}
		end
		definirArgent(joueur, d.argent - PRIX_HELICO)
		d.helico = true
		joueur:SetAttribute("PeutVoler", true)
		-- Garde-le sur le toit de ton plus grand batiment
		local meilleure = nil
		for _, p in ipairs(parcelles) do
			if p.etat == "possede" and p.proprietaire == joueur and p.typeIndex and p.typeIndex >= 7 then
				if not meilleure or (p.niveau or 1) > (meilleure.niveau or 1) then
					meilleure = p
				end
			end
		end
		if meilleure then
			meilleure.helicoAffichee = true
			appliquerPersonnalisation(meilleure)
		end
		notifier(joueur, "Helicoptere livre sur ton toit ! Appuie sur G pour voler !", true)
		return {ok = true, message = "Helicoptere achete ! Vol libre avec G."}
	end

	if action == "voiture" then
		for _, style in ipairs(STYLES_VOITURE) do
			if style.nom == argument then
				if d.styleVoiture == style.nom then
					return {ok = false, message = "Tu as deja ce style de voiture."}
				end
				if d.argent < style.prix then
					return {ok = false, message = "Il te faut " .. formatMontant(style.prix) .. " $ !"}
				end
				definirArgent(joueur, d.argent - style.prix)
				d.styleVoiture = style.nom
				creerVoiture(joueur, style)
				return {ok = true, message = style.label .. " livree pres du parking ! Monte dedans."}
			end
		end
		return {ok = false, message = "Style inconnu."}
	end

	return {ok = false, message = "Action inconnue."}
end


-- ============================================================ v4 : journal, urgences, statistiques
-- Journal d'activite (feature 74)
enregistrerJournal = function(joueur, texte)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	d.journal = d.journal or {}
	table.insert(d.journal, 1, {t = os.time(), txt = tostring(texte)})
	while #d.journal > 30 do
		table.remove(d.journal)
	end
end

-- Camions de pompiers / ambulances avec gyrophares pendant les evenements (feature 58)
lancerUrgence = function(donnees, type)
	if not donnees or not donnees.position then
		return
	end
	local estFeu = (type == "pompiers")
	local modele = Instance.new("Model")
	local corps = Instance.new("Part")
	corps.Anchored = true
	corps.Size = Vector3.new(6, 2.4, 2.6)
	corps.Color = estFeu and Color3.fromRGB(200, 50, 40) or Color3.fromRGB(240, 240, 245)
	corps.Material = Enum.Material.SmoothPlastic
	corps.Parent = modele
	local gyros = {}
	for i = 1, 2 do
		local gyro = Instance.new("Part")
		gyro.Anchored = true
		gyro.CanCollide = false
		gyro.Size = Vector3.new(0.4, 0.4, 1.2)
		gyro.Color = (i == 1) and Color3.fromRGB(255, 40, 40) or Color3.fromRGB(40, 80, 255)
		gyro.Material = Enum.Material.Neon
		gyro.CFrame = corps.CFrame * CFrame.new(0, 1.5, (i == 1) and -0.7 or 0.7)
		gyro.Parent = modele
		table.insert(gyros, gyro)
	end
	modele.PrimaryPart = corps
	modele.Parent = ville
	local pos = donnees.position
	local depart = CFrame.new(pos.X, 1.4, pos.Z + 40)
	-- gyros clignotants pendant toute l'intervention
	local clignote = true
	task.spawn(function()
		local bascule = false
		while clignote and modele.Parent do
			bascule = not bascule
			for i, gyro in ipairs(gyros) do
				gyro.Transparency = ((i == 1) == bascule) and 0 or 0.85
			end
			task.wait(0.25)
		end
	end)
	-- trajet aller (par la route la plus proche en z)
	local zRoute = (pos.Z + 40 >= 54) and 54 or ((pos.Z + 40 >= 0) and 0 or -54)
	-- deplacement en 3 etapes
	local function etaper(departE, arriveeE, duree)
		local valeur = Instance.new("CFrameValue")
		valeur.Value = departE
		valeur.Changed:Connect(function(nouvelle)
			modele:PivotTo(nouvelle)
		end)
		modele:PivotTo(departE)
		local tw = TweenService:Create(valeur, TweenInfo.new(duree, Enum.EasingStyle.Linear), {Value = arriveeE})
		tw:Play()
		tw.Completed:Wait()
		valeur:Destroy()
	end
	etaper(depart, CFrame.new(pos.X, 1.4, zRoute + 2.5), 1.5)
	etaper(CFrame.new(pos.X, 1.4, zRoute + 2.5), CFrame.new(pos.X, 1.4, pos.Z + 22), 2)
	task.wait(6)
	etaper(CFrame.new(pos.X, 1.4, pos.Z + 22), CFrame.new(pos.X, 1.4, zRoute + 2.5), 2)
	etaper(CFrame.new(pos.X, 1.4, zRoute + 2.5), depart, 1.5)
	clignote = false
	modele:Destroy()
end

-- Echantillonnage de la richesse pour le graphique (feature 73)
task.spawn(function()
	while true do
		task.wait(30)
		for _, joueur in ipairs(Players:GetPlayers()) do
			local d = obtenirDonnees(joueur)
			if d then
				d.stats = d.stats or {}
				d.stats.histoire = d.stats.histoire or {}
				table.insert(d.stats.histoire, math.floor(richesseJoueur(d)))
				while #d.stats.histoire > 30 do
					table.remove(d.stats.histoire, 1)
				end
			end
		end
	end
end)

-- ============================================================ v4 : nouveaux batiments (types 14 a 18)
-- 14-17 : ile de luxe / cite flottante. 18 : zone deserte.
TYPES_BATIMENTS[14] = {nom = "Villa de luxe", prix = 2000000, revenu = 9000, couleur = Color3.fromRGB(240, 170, 190), largeur = 14, profondeur = 14, hauteur = 12}
TYPES_BATIMENTS[15] = {nom = "Residence royale", prix = 5000000, revenu = 20000, couleur = Color3.fromRGB(210, 175, 90), largeur = 16, profondeur = 16, hauteur = 18}
TYPES_BATIMENTS[16] = {nom = "Tour doree", prix = 10000000, revenu = 40000, couleur = Color3.fromRGB(255, 210, 80), largeur = 18, profondeur = 18, hauteur = 40}
TYPES_BATIMENTS[17] = {nom = "Pyramide d'or", prix = 25000000, revenu = 90000, couleur = Color3.fromRGB(255, 230, 120), largeur = 20, profondeur = 20, hauteur = 30}
TYPES_BATIMENTS[18] = {nom = "Terrain vague", prix = 800, revenu = 40, couleur = Color3.fromRGB(194, 178, 128), largeur = 10, profondeur = 10, hauteur = 3}

-- ============================================================ v4 : creation de parcelles avancees
local function creerParcelleAvancee(index, position, options)
	options = options or {}
	local typeIndex = options.typeIndex
	local nomAffiche = TYPES_BATIMENTS[typeIndex].nom

	local modele = Instance.new("Model")
	modele.Name = "Parcelle" .. index

	local socle = Instance.new("Part")
	socle.Name = "Socle"
	socle.Anchored = true
	socle.TopSurface = Enum.SurfaceType.Smooth
	socle.BottomSurface = Enum.SurfaceType.Smooth
	socle.Size = Vector3.new(28, 1, 28)
	socle.CFrame = CFrame.new(position + Vector3.new(0, 0.5, 0))
	socle.Color = options.socleCouleur or Color3.fromRGB(115, 115, 115)
	socle.Material = options.socleMateriau or Enum.Material.Concrete
	socle.Parent = modele

	local donnees = {
		index = index,
		typeIndex = typeIndex,
		speciale = nil,
		position = position,
		socle = socle,
		labelPanneau = creerPanneau(socle, 6),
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
		desert = options.desert or nil,
		fantome = options.fantome or nil,
		villeLuxe = options.villeLuxe or nil,
		villeFlottante = options.villeFlottante or nil,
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
		if donnees.etat == "libre" then
			acheter(joueur, donnees)
		elseif donnees.etat == "possede" and donnees.ouvertCo and not donnees.coproprietaire and donnees.proprietaire ~= joueur then
			gererCoPropriete(joueur, donnees)
		elseif donnees.etat == "possede" and donnees.typeIndex == 19 then
			ouvrirMenuConstruire(joueur, donnees)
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
	return donnees
end

-- ============================================================ v4 : ile de luxe (features 61 et 62)
local plateformeIle = creerPartie(Vector3.new(150, 2, 110), Vector3.new(0, -0.5, 250), Color3.fromRGB(227, 205, 160), Enum.Material.Sand)
plateformeIle.Name = "IleDeLuxe"
-- extension de l'eau jusqu'a l'ile
local eauLarge = creerPartie(Vector3.new(280, 1, 100), Vector3.new(0, 0.1, 194), Color3.fromRGB(60, 110, 170), Enum.Material.Glass)
eauLarge.Transparency = 0.35
eauLarge.Name = "EauLarge"
-- decor : palmiers
for _, palmier in ipairs({{-55, 215}, {55, 215}, {-55, 285}, {55, 285}, {0, 296}}) do
	local tronc = Instance.new("Part")
	tronc.Anchored = true
	tronc.Size = Vector3.new(1.4, 9, 1.4)
	tronc.Color = Color3.fromRGB(120, 85, 50)
	tronc.CFrame = CFrame.new(palmier[1], 4.5, palmier[2])
	tronc.Parent = ville
	local feuillage = Instance.new("Part")
	feuillage.Anchored = true
	feuillage.Shape = Enum.PartType.Ball
	feuillage.Size = Vector3.new(6, 4, 6)
	feuillage.Color = Color3.fromRGB(70, 160, 80)
	feuillage.CFrame = CFrame.new(palmier[1], 10, palmier[2])
	feuillage.Parent = ville
end

-- parcelles de luxe (indices 25 a 28) : necessitent 1 reincarnation
creerParcelleAvancee(25, Vector3.new(-40, 0, 228), {typeIndex = 14, villeLuxe = true, socleCouleur = Color3.fromRGB(230, 200, 150)})
creerParcelleAvancee(26, Vector3.new(40, 0, 228), {typeIndex = 14, villeLuxe = true, socleCouleur = Color3.fromRGB(230, 200, 150)})
creerParcelleAvancee(27, Vector3.new(-40, 0, 272), {typeIndex = 15, villeLuxe = true, socleCouleur = Color3.fromRGB(230, 200, 150)})
creerParcelleAvancee(28, Vector3.new(40, 0, 272), {typeIndex = 16, villeLuxe = true, socleCouleur = Color3.fromRGB(230, 200, 150)})

-- bateau faisant la navette quai <-> ile (feature 62)
local bateau = Instance.new("Model")
local coque = Instance.new("Part")
coque.Anchored = true
coque.Size = Vector3.new(6, 1.4, 14)
coque.Color = Color3.fromRGB(240, 240, 250)
coque.Material = Enum.Material.SmoothPlastic
coque.Parent = bateau
local cabineBateau = Instance.new("Part")
cabineBateau.Anchored = true
cabineBateau.Size = Vector3.new(4, 2, 5)
cabineBateau.Color = Color3.fromRGB(80, 140, 220)
cabineBateau.CFrame = coque.CFrame * CFrame.new(0, 1.6, 2)
cabineBateau.Parent = bateau
bateau.PrimaryPart = coque
bateau.Parent = ville
deplacerEnBoucle(bateau, CFrame.new(0, 0.8, 136), CFrame.new(0, 0.8, 226), 9, true)

-- embarcadere : teleporteur "traversee en bateau" (gratuite)
local function creerTeleporteur(position, destination, texteAction, couleur)
	local pad = Instance.new("Part")
	pad.Anchored = true
	pad.CanCollide = false
	pad.Size = Vector3.new(6, 0.4, 6)
	pad.Color = couleur or Color3.fromRGB(120, 200, 250)
	pad.Material = Enum.Material.Neon
	pad.CFrame = CFrame.new(position)
	pad.Parent = ville
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = "Teleporteur"
	prompt.ActionText = texteAction
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0.5
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = pad
	prompt.Triggered:Connect(function(joueur)
		local perso = joueur.Character
		local racine = perso and perso:FindFirstChild("HumanoidRootPart")
		if racine then
			racine.CFrame = CFrame.new(destination + Vector3.new(0, 4, 0))
		end
	end)
	return pad
end

creerTeleporteur(Vector3.new(10, 1.2, 129), Vector3.new(0, 1, 250), "Traverser en bateau vers l'ile de luxe", Color3.fromRGB(90, 170, 250))
creerTeleporteur(Vector3.new(10, 1.2, 250), Vector3.new(0, 1, 129), "Retourner au port", Color3.fromRGB(90, 170, 250))

-- ============================================================ v4 : cite flottante (feature 68)
local plateformeCiel = creerPartie(Vector3.new(130, 2, 130), Vector3.new(260, 129.5, 0), Color3.fromRGB(225, 230, 245), Enum.Material.SmoothPlastic)
plateformeCiel.Name = "CiteFlottante"
for i = 1, 8 do
	local nuage = Instance.new("Part")
	nuage.Anchored = true
	nuage.CanCollide = false
	nuage.Shape = Enum.PartType.Ball
	nuage.Size = Vector3.new(18, 10, 14)
	nuage.Color = Color3.fromRGB(250, 250, 255)
	nuage.Material = Enum.Material.SmoothPlastic
	nuage.Transparency = 0.35
	nuage.CFrame = CFrame.new(180 + math.random(0, 160), 118 + math.random(0, 10), -90 + math.random(0, 180))
	nuage.Parent = ville
end
creerParcelleAvancee(29, Vector3.new(230, 130, -30), {typeIndex = 15, villeFlottante = true, socleCouleur = Color3.fromRGB(240, 245, 255)})
creerParcelleAvancee(30, Vector3.new(290, 130, -30), {typeIndex = 16, villeFlottante = true, socleCouleur = Color3.fromRGB(240, 245, 255)})
creerParcelleAvancee(31, Vector3.new(230, 130, 30), {typeIndex = 16, villeFlottante = true, socleCouleur = Color3.fromRGB(240, 245, 255)})
creerParcelleAvancee(32, Vector3.new(290, 130, 30), {typeIndex = 17, villeFlottante = true, socleCouleur = Color3.fromRGB(240, 245, 255)})
creerTeleporteur(Vector3.new(260, 131.2, 60), Vector3.new(0, 1, 125), "Redescendre dans la ville", Color3.fromRGB(200, 160, 250))

-- ============================================================ v4 : zone deserte (feature 66)
local plateformeDesert = creerPartie(Vector3.new(110, 2, 170), Vector3.new(-195, -0.5, 0), Color3.fromRGB(216, 190, 130), Enum.Material.Sand)
plateformeDesert.Name = "ZoneDeserte"
creerPartie(Vector3.new(50, 2, 12), Vector3.new(-165, 0, 0), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt).Name = "RouteDesert"
for i = 1, 5 do
	local cactus = Instance.new("Part")
	cactus.Anchored = true
	cactus.Size = Vector3.new(1.6, 5 + math.random(0, 3), 1.6)
	cactus.Color = Color3.fromRGB(80, 140, 70)
	cactus.CFrame = CFrame.new(-235 + math.random(0, 70), 3, -75 + math.random(0, 150))
	cactus.Parent = ville
end
creerParcelleAvancee(33, Vector3.new(-210, 0, -40), {typeIndex = 18, desert = true, socleCouleur = Color3.fromRGB(200, 175, 120), socleMateriau = Enum.Material.Sand})
creerParcelleAvancee(34, Vector3.new(-210, 0, 0), {typeIndex = 18, desert = true, socleCouleur = Color3.fromRGB(200, 175, 120), socleMateriau = Enum.Material.Sand})
creerParcelleAvancee(35, Vector3.new(-210, 0, 40), {typeIndex = 18, desert = true, socleCouleur = Color3.fromRGB(200, 175, 120), socleMateriau = Enum.Material.Sand})
creerTeleporteur(Vector3.new(-165, 1.2, 20), Vector3.new(0, 1, 125), "Retour au centre-ville", Color3.fromRGB(230, 200, 120))
creerTeleporteur(Vector3.new(-20, 1.2, 125), Vector3.new(-195, 1, 0), "Aller a la zone deserte", Color3.fromRGB(230, 200, 120))

-- ============================================================ v4 : quartier fantome (feature 67)
local ruines = {{-40, -122}, {40, -122}}
for index, ruine in ipairs(ruines) do
	-- petit decor de ruines autour
	for r = 1, 3 do
		local debris = Instance.new("Part")
		debris.Anchored = true
		debris.Size = Vector3.new(3 + math.random(0, 4), 1 + math.random(0, 3), 3)
		debris.Color = Color3.fromRGB(90, 90, 92)
		debris.Material = Enum.Material.Concrete
		debris.CFrame = CFrame.new(ruine[1] + math.random(-18, 18), 1, ruine[2] + math.random(-18, 18)) * CFrame.Angles(0, math.rad(math.random(0, 90)), math.rad(8))
		debris.Parent = ville
	end
	creerParcelleAvancee(35 + index, Vector3.new(ruine[1], 0, ruine[2]), {typeIndex = 2, fantome = true, socleCouleur = Color3.fromRGB(70, 70, 72)})
end
local fantomeRenove = false
task.spawn(function()
	while not fantomeRenove do
		task.wait(10)
		local toutesRenovees = true
		for _, donnees in ipairs(parcelles) do
			if donnees.fantome then
				if donnees.etat ~= "possede" or donnees.niveau < 3 then
					toutesRenovees = false
					break
				end
			end
		end
		if toutesRenovees then
			fantomeRenove = true
			for _, donnees in ipairs(parcelles) do
				if donnees.fantome and donnees.proprietaire then
					definirArgent(donnees.proprietaire, (obtenirDonnees(donnees.proprietaire).argent or 0) + 250000)
					notifier(donnees.proprietaire, "QUARTIER FANTOME RENOVE ! Prime de 250 000 $ !", true)
					if gagnerXP then
						gagnerXP(donnees.proprietaire, 150)
					end
					if enregistrerJournal then
						enregistrerJournal(donnees.proprietaire, "Quartier fantome renove : +250 000 $")
					end
				end
			end
			for _, joueur in ipairs(Players:GetPlayers()) do
				notifier(joueur, "Le quartier fantome a ete entierement renove !", true)
			end
		end
	end
end)

-- ============================================================ v4 : sous-sol, parking et casino (feature 63)
local solSousSol = creerPartie(Vector3.new(90, 2, 90), Vector3.new(0, -26, 0), Color3.fromRGB(60, 60, 66), Enum.Material.Concrete)
solSousSol.Name = "SolSousSol"
local plafondSousSol = creerPartie(Vector3.new(90, 1, 90), Vector3.new(0, -6, 0), Color3.fromRGB(45, 45, 50), Enum.Material.Concrete)
plafondSousSol.CanCollide = true
-- places de parking peintes
for ligne = 1, 2 do
	for col = 1, 5 do
		local place = Instance.new("Part")
		place.Anchored = true
		place.CanCollide = false
		place.Size = Vector3.new(5, 0.1, 9)
		place.Color = Color3.fromRGB(230, 230, 120)
		place.Transparency = 0.4
		place.CFrame = CFrame.new(-30 + (col - 1) * 8, -24.9, -30 + (ligne - 1) * 12)
		place.Parent = ville
	end
end
-- casino
local tableCasino = Instance.new("Part")
tableCasino.Anchored = true
tableCasino.Size = Vector3.new(10, 1.2, 6)
tableCasino.Color = Color3.fromRGB(40, 120, 70)
tableCasino.Material = Enum.Material.Fabric
tableCasino.CFrame = CFrame.new(25, -24.4, 0)
tableCasino.Parent = ville
local enseigneCasino = Instance.new("Part")
enseigneCasino.Anchored = true
enseigneCasino.CanCollide = false
enseigneCasino.Size = Vector3.new(12, 2, 0.5)
enseigneCasino.Color = Color3.fromRGB(255, 60, 120)
enseigneCasino.Material = Enum.Material.Neon
enseigneCasino.CFrame = CFrame.new(25, -14, -3)
enseigneCasino.Parent = ville
local promptCasino = Instance.new("ProximityPrompt")
promptCasino.ObjectText = "CASINO (entree 10 000 $)"
promptCasino.ActionText = "Jouer une main (E)"
promptCasino.KeyboardKeyCode = Enum.KeyCode.E
promptCasino.HoldDuration = 0.5
promptCasino.MaxActivationDistance = 10
promptCasino.RequiresLineOfSight = false
promptCasino.Parent = tableCasino
promptCasino.Triggered:Connect(function(joueur)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	if d.argent < 10000 then
		notifier(joueur, "Il te faut 10 000 $ pour jouer au casino !", false)
		return
	end
	definirArgent(joueur, d.argent - 10000)
	local de = math.random(1, 100)
	if de <= 5 then
		definirArgent(joueur, (obtenirDonnees(joueur).argent or 0) + 90000)
		notifier(joueur, "JACKPOT ! +90 000 $ !", true)
		if enregistrerJournal then
			enregistrerJournal(joueur, "Casino : JACKPOT +90 000 $")
		end
	elseif de <= 40 then
		definirArgent(joueur, (obtenirDonnees(joueur).argent or 0) + 22000)
		notifier(joueur, "Gagne ! +22 000 $ (mise de 10 000 $).", true)
		if enregistrerJournal then
			enregistrerJournal(joueur, "Casino : +22 000 $")
		end
	else
		notifier(joueur, "Perdu... La maison gagne toujours (-10 000 $).", false)
		if enregistrerJournal then
			enregistrerJournal(joueur, "Casino : -10 000 $")
		end
	end
end)

-- trappe d'acces au sous-sol + remontee (feature 63)
creerTeleporteur(Vector3.new(-14, 1.2, 125), Vector3.new(0, -24, 20), "Descendre au sous-sol (parking + casino)", Color3.fromRGB(180, 180, 200))
creerTeleporteur(Vector3.new(0, -24, 40), Vector3.new(-14, 1, 125), "Remonter en surface", Color3.fromRGB(180, 180, 200))

-- ============================================================ v4 : metro souterrain (feature 53)
local function creerStationMetro(xSurface)
	local entree = creerPartie(Vector3.new(8, 0.4, 8), Vector3.new(xSurface, 0.4, 40), Color3.fromRGB(90, 90, 200), Enum.Material.Neon)
	entree.Name = "EntreeMetro"
	local quai = creerPartie(Vector3.new(30, 1, 12), Vector3.new(xSurface, -12.5, 20), Color3.fromRGB(80, 80, 90), Enum.Material.Concrete)
	quai.Name = "QuaiMetro"
	local eclairage = Instance.new("Part")
	eclairage.Anchored = true
	eclairage.CanCollide = false
	eclairage.Size = Vector3.new(28, 0.3, 1)
	eclairage.Color = Color3.fromRGB(255, 250, 220)
	eclairage.Material = Enum.Material.Neon
	eclairage.CFrame = CFrame.new(xSurface, -7, 20)
	eclairage.Parent = ville
	creerTeleporteur(Vector3.new(xSurface, 1.2, 40), Vector3.new(xSurface, -11, 20), "Descendre au metro", Color3.fromRGB(90, 90, 200))
	creerTeleporteur(Vector3.new(xSurface, -11, 27), Vector3.new(xSurface, 1, 40), "Remonter a la surface", Color3.fromRGB(90, 90, 200))
	return quai
end
creerStationMetro(-90)
creerStationMetro(90)
-- tunnel de verre entre les deux stations
local tunnelMetro = creerPartie(Vector3.new(150, 10, 12), Vector3.new(0, -10, 20), Color3.fromRGB(150, 200, 255), Enum.Material.Glass)
tunnelMetro.Transparency = 0.75
tunnelMetro.CanCollide = false
tunnelMetro.Name = "TunnelMetro"
-- rame qui fait la navette
local rame = Instance.new("Model")
local corpsRame = Instance.new("Part")
corpsRame.Anchored = true
corpsRame.Size = Vector3.new(24, 4, 6)
corpsRame.Color = Color3.fromRGB(220, 220, 235)
corpsRame.Material = Enum.Material.Metal
corpsRame.Parent = rame
rame.PrimaryPart = corpsRame
rame.Parent = ville
deplacerEnBoucle(rame, CFrame.new(-90, -10, 32), CFrame.new(90, -10, 32), 18, true)
-- liaison directe entre stations
creerTeleporteur(Vector3.new(-90, -11, 14), Vector3.new(90, -11, 20), "Aller a la station Est", Color3.fromRGB(90, 90, 200))
creerTeleporteur(Vector3.new(90, -11, 14), Vector3.new(-90, -11, 20), "Aller a la station Ouest", Color3.fromRGB(90, 90, 200))

-- ============================================================ v4 : teleporteurs de quartiers (feature 69)
creerTeleporteur(Vector3.new(14, 1.2, 125), Vector3.new(0, 1, 250), "Teleporteur : ile de luxe", Color3.fromRGB(240, 200, 90))
creerTeleporteur(Vector3.new(-14, 1.2, 250), Vector3.new(260, 131, 0), "Teleporteur : cite flottante", Color3.fromRGB(200, 160, 250))
creerTeleporteur(Vector3.new(260, 131.2, -60), Vector3.new(0, 1, 125), "Teleporteur : centre-ville", Color3.fromRGB(200, 160, 250))
creerTeleporteur(Vector3.new(30, 1.2, 129), Vector3.new(-195, 1, 0), "Teleporteur : zone deserte", Color3.fromRGB(230, 200, 120))

-- ============================================================ v4 : coffres caches (feature 65)
local COFFRES = {
	{Vector3.new(125, 2, -120), "Coffre cache (nord-est)"},
	{Vector3.new(30, 2, 136), "Coffre cache (sur le quai)"},
	{Vector3.new(-240, 2, -70), "Coffre cache (desert)"},
	{Vector3.new(60, 2, 290), "Coffre cache (ile de luxe)"},
	{Vector3.new(35, -24.6, 30), "Coffre cache (sous-sol)"},
}
for _, coffreInfo in ipairs(COFFRES) do
		local coffre = Instance.new("Part")
		coffre.Anchored = true
		coffre.Size = Vector3.new(3, 2, 2)
		coffre.Color = Color3.fromRGB(200, 150, 40)
		coffre.Material = Enum.Material.Metal
		coffre.CFrame = CFrame.new(coffreInfo[1]) * CFrame.Angles(0, math.rad(math.random(0, 180)), 0)
		coffre.Parent = ville
		local brillance = Instance.new("PointLight")
		brillance.Color = Color3.fromRGB(255, 200, 80)
		brillance.Range = 12
		brillance.Parent = coffre
		coffre.Touched:Connect(function(touche)
			local perso = touche and touche.Parent
			local joueur = perso and Players:GetPlayerFromCharacter(perso)
			if not joueur then
				return
			end
			local d = obtenirDonnees(joueur)
			if not d then
				return
			end
			if coffre.Transparency < 0.5 then
				local jourActuel = os.date("%j")
				if d.coffres.jour ~= jourActuel then
					d.coffres = {jour = jourActuel, nombre = 0}
				end
				if (d.coffres.nombre or 0) >= 3 then
					notifier(joueur, "Tu as deja ouvert 3 coffres aujourd'hui ! Reviens demain.", false)
					return
				end
				d.coffres.nombre = (d.coffres.nombre or 0) + 1
				definirArgent(joueur, d.argent + 2000)
				notifier(joueur, "Coffre trouve ! +2 000 $ (" .. d.coffres.nombre .. "/3 aujourd'hui)", true)
				if gagnerXP then
					gagnerXP(joueur, 10)
				end
				if enregistrerJournal then
					enregistrerJournal(joueur, "Coffre trouve : +2 000 $")
				end
				coffre.Transparency = 1
				brillance.Enabled = false
				task.delay(120, function()
					coffre.Transparency = 0
					brillance.Enabled = true
				end)
			end
		end)
end

-- ============================================================ v4 : parkour sur les toits (feature 64)
task.spawn(function()
	local etapes = {
		Vector3.new(125, 6, 118),
		Vector3.new(125, 10, 104),
		Vector3.new(118, 14, 92),
		Vector3.new(125, 18, 80),
		Vector3.new(118, 22, 68),
		Vector3.new(125, 26, 56),
	}
	for index, pos in ipairs(etapes) do
		local marche = Instance.new("Part")
		marche.Anchored = true
		marche.Size = Vector3.new(6, 1, 6)
		marche.Color = Color3.fromRGB(200, 80, 60)
		marche.Material = Enum.Material.WoodPlanks
		marche.CFrame = CFrame.new(pos)
		marche.Parent = ville
	end
	local trophee = Instance.new("Part")
	trophee.Name = "TropheeParkour"
	trophee.Anchored = true
	trophee.Shape = Enum.PartType.Ball
	trophee.Size = Vector3.new(3, 3, 3)
	trophee.Color = Color3.fromRGB(255, 215, 60)
	trophee.Material = Enum.Material.Neon
	trophee.CFrame = CFrame.new(125, 31, 44)
	trophee.Parent = ville
	local lumiere = Instance.new("PointLight")
	lumiere.Color = Color3.fromRGB(255, 215, 60)
	lumiere.Range = 16
	lumiere.Brightness = 2
	lumiere.Parent = trophee
	trophee.Touched:Connect(function(touche)
		local perso = touche and touche.Parent
		local joueur = perso and Players:GetPlayerFromCharacter(perso)
		if not joueur then
			return
		end
		local d = obtenirDonnees(joueur)
		if not d then
			return
		end
		local jourActuel = os.date("%j")
		if d.parcour.jour == jourActuel and d.parcour.fait then
			return
		end
		d.parcour = {jour = jourActuel, fait = true}
		definirArgent(joueur, d.argent + 5000)
		notifier(joueur, "PARKOUR REUSSI ! Bonus de 5 000 $ ! (1x/jour)", true)
		if gagnerXP then
			gagnerXP(joueur, 40)
		end
		if enregistrerJournal then
			enregistrerJournal(joueur, "Parkour des toits reussi : +5 000 $")
		end
	end)
end)

-- ============================================================ v4 : meteo (feature 56)
local LightingService = game:GetService("Lighting")
etatMonde.meteo = {type = "clair"}
local dossierMeteo = Instance.new("Folder")
dossierMeteo.Name = "Ville_Meteo"
dossierMeteo.Parent = ville
local emitterPluie, emitterNeige
do
	local zonePluie = Instance.new("Part")
	zonePluie.Anchored = true
	zonePluie.CanCollide = false
	zonePluie.Transparency = 1
	zonePluie.Size = Vector3.new(280, 1, 300)
	zonePluie.CFrame = CFrame.new(0, 70, 0)
	zonePluie.Parent = dossierMeteo
	emitterPluie = Instance.new("ParticleEmitter")
	emitterPluie.Rate = 220
	emitterPluie.Lifetime = NumberRange.new(1.4, 2)
	emitterPluie.Speed = NumberRange.new(55, 65)
	emitterPluie.Color = ColorSequence.new(Color3.fromRGB(150, 190, 255))
	emitterPluie.Size = NumberSequence.new(0.35)
	emitterPluie.Transparency = NumberSequence.new(0.35)
	emitterPluie.Acceleration = Vector3.new(0, -30, 0)
	emitterPluie.Enabled = false
	emitterPluie.Parent = zonePluie
	local zoneNeige = zonePluie:Clone()
	zoneNeige.Parent = dossierMeteo
	emitterNeige = zoneNeige:FindFirstChildOfClass("ParticleEmitter")
	emitterNeige.Rate = 90
	emitterNeige.Lifetime = NumberRange.new(6, 9)
	emitterNeige.Speed = NumberRange.new(4, 7)
	emitterNeige.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
	emitterNeige.Size = NumberSequence.new(0.5)
	emitterNeige.Acceleration = Vector3.new(2, -2, 0)
	emitterNeige.Enabled = false
end
local function definirMeteo(nouveauType)
	etatMonde.meteo.type = nouveauType
	emitterPluie.Enabled = (nouveauType == "pluie" or nouveauType == "orage")
	emitterNeige.Enabled = (nouveauType == "neige")
	local texteMeteo = {clair = "Ciel degage", pluie = "Il pleut sur la ville !", orage = "ORAGE ! Attention aux eclairs !", neige = "Il neige sur la ville !"}
	for _, joueur in ipairs(Players:GetPlayers()) do
		notifier(joueur, "METEO : " .. (texteMeteo[nouveauType] or nouveauType), nouveauType ~= "orage")
	end
end
task.spawn(function()
	local typesMeteo = {"clair", "pluie", "clair", "neige", "orage", "clair"}
	local indexMeteo = 1
	while true do
		task.wait(120 + math.random(0, 180))
		indexMeteo = (indexMeteo % #typesMeteo) + 1
		definirMeteo(typesMeteo[indexMeteo])
	end
end)
-- eclairs pendant l'orage
task.spawn(function()
	while true do
		task.wait(2)
		if etatMonde.meteo.type == "orage" and math.random() < 0.4 then
			local ancienneBrillance = LightingService.Brightness
			LightingService.Brightness = 6
			task.wait(0.12)
			LightingService.Brightness = ancienneBrillance
		end
	end
end)

-- ============================================================ v4 : eclairage public (feature 60)
local lampadaires = {}
for _, zRoute in ipairs({-54, 0, 54}) do
	for _, xRoute in ipairs({-105, -63, -21, 21, 63, 105}) do
		local poteau = Instance.new("Part")
		poteau.Anchored = true
		poteau.Size = Vector3.new(0.6, 9, 0.6)
		poteau.Color = Color3.fromRGB(70, 70, 75)
		poteau.Material = Enum.Material.Metal
		poteau.CFrame = CFrame.new(xRoute, 4.5, zRoute + 7)
		poteau.Parent = ville
		local ampoule = Instance.new("Part")
		ampoule.Anchored = true
		ampoule.CanCollide = false
		ampoule.Size = Vector3.new(2, 0.5, 1.2)
		ampoule.Color = Color3.fromRGB(120, 120, 110)
		ampoule.Material = Enum.Material.SmoothPlastic
		ampoule.CFrame = poteau.CFrame * CFrame.new(0, 4.6, 0)
		ampoule.Parent = ville
		table.insert(lampadaires, ampoule)
	end
end
task.spawn(function()
	while true do
		local nuit = LightingService.ClockTime >= 18 or LightingService.ClockTime < 6
		for _, ampoule in ipairs(lampadaires) do
			if nuit then
				ampoule.Material = Enum.Material.Neon
				ampoule.Color = Color3.fromRGB(255, 240, 190)
			else
				ampoule.Material = Enum.Material.SmoothPlastic
				ampoule.Color = Color3.fromRGB(120, 120, 110)
			end
		end
		task.wait(5)
	end
end)

-- ============================================================ v4 : feux tricolores + voitures qui s'arretent (features 52)
local feuxEtat = {vert = true}
local periodeFeu = 8
task.spawn(function()
	while true do
		task.wait(periodeFeu)
		feuxEtat.vert = not feuxEtat.vert
	end
end)
-- poteaux de feu aux intersections (0, -54) et (0, 54)
local lampesFeu = {}
for _, zCarrefour in ipairs({-54, 54}) do
	for cote = -1, 1, 2 do
		local poteau = Instance.new("Part")
		poteau.Anchored = true
		poteau.Size = Vector3.new(0.5, 7, 0.5)
		poteau.Color = Color3.fromRGB(60, 60, 65)
		poteau.CFrame = CFrame.new(cote * 8, 3.5, zCarrefour + cote * 7)
		poteau.Parent = ville
		local lampe = Instance.new("Part")
		lampe.Anchored = true
		lampe.CanCollide = false
		lampe.Shape = Enum.PartType.Ball
		lampe.Size = Vector3.new(1.2, 1.2, 1.2)
		lampe.Material = Enum.Material.Neon
		lampe.CFrame = poteau.CFrame * CFrame.new(0, 3.9, 0)
		lampe.Parent = ville
		table.insert(lampesFeu, lampe)
	end
end
task.spawn(function()
	while true do
		local couleur = feuxEtat.vert and Color3.fromRGB(60, 230, 80) or Color3.fromRGB(255, 50, 50)
		for _, lampe in ipairs(lampesFeu) do
			lampe.Color = couleur
		end
		task.wait(0.5)
	end
end)
-- voitures intelligentes : ralentissent et s'arretent au rouge
task.spawn(function()
	local couleursIntelligentes = {
		Color3.fromRGB(180, 60, 200),
		Color3.fromRGB(70, 200, 200),
		Color3.fromRGB(230, 130, 60),
		Color3.fromRGB(120, 120, 230),
	}
	local indexCouleur = 1
	for _, zRoute in ipairs({-54, 54}) do
		for direction = -1, 1, 2 do
			local voiture = creerVehicule(couleursIntelligentes[indexCouleur], Vector3.new(4.5, 1.2, 2.2), true)
			indexCouleur = indexCouleur + 1
			voiture.Parent = ville
			local angle = math.rad(direction * 90)
			local zVoie = zRoute + direction * 2.5
			local x = -130 * direction
			task.spawn(function()
				while voiture.Parent do
					local delta = task.wait(0.05)
					local prochainX = x + direction * 14 * delta
					local arret = (not feuxEtat.vert) and math.abs(x) > 6 and math.abs(prochainX) <= 6
					if arret then
						prochainX = math.sign(prochainX) * 6.01
					end
					x = prochainX
					voiture:PivotTo(CFrame.new(x, 1, zVoie) * CFrame.Angles(0, angle, 0))
					if math.abs(x) > 130 then
						x = -130 * direction
					end
				end
			end)
		end
	end
end)

-- ============================================================ v4 : camions de livraison (feature 57)
-- Chaque camion roule sur la route centrale (z = 0), s'arrete 3 s devant les
-- commerces (x = -63, 21 et 63) puis repart au depot pour une nouvelle tournee.
task.spawn(function()
	local arretsLivraison = {-63, 21, 63}
	for index, xDepart in ipairs({-120, 120}) do
		local camion = creerVehicule(Color3.fromRGB(210, 160, 60), Vector3.new(7, 2.4, 3), true)
		camion.Name = "CamionLivraison"
		camion.Parent = ville
		task.spawn(function()
			local direction = (index == 1) and 1 or -1
			local angle = math.rad(direction * 90)
			local zVoie = direction * 2.5
			local function roulerVers(xCible)
				while camion.Parent and math.abs(xCible - xDepart) >= 0 do
					local reste = xCible - xDepart
					if math.abs(reste) < 0.6 then
						xDepart = xCible
						break
					end
					xDepart = xDepart + math.sign(reste) * 10 * task.wait(0.05)
					camion:PivotTo(CFrame.new(xDepart, 1.4, zVoie) * CFrame.Angles(0, angle, 0))
				end
			end
			while camion.Parent do
				-- tournee : arrets devant les commerces dans l'ordre du trajet
				local ordre = {}
				for _, arret in ipairs(arretsLivraison) do
					if (arret - xDepart) * direction >= 0 then
						table.insert(ordre, arret)
					end
				end
				table.sort(ordre, function(a, b)
					return (a - xDepart) * direction < (b - xDepart) * direction
				end)
				for _, arret in ipairs(ordre) do
					roulerVers(arret)
					task.wait(3) -- livraison : 3 secondes a l'arret
				end
				-- retour au depot (extremite de la route) puis nouvelle tournee
				roulerVers(-direction * 120)
				task.wait(2)
			end
		end)
	end
end)

-- ============================================================ v4 : helicopteres dans le ciel (feature 54)
task.spawn(function()
	for index, centre in ipairs({Vector3.new(0, 70, 0), Vector3.new(0, 85, 60)}) do
		local helico = Instance.new("Model")
		local corpsH = Instance.new("Part")
		corpsH.Anchored = true
		corpsH.Size = Vector3.new(6, 2, 10)
		corpsH.Color = index == 1 and Color3.fromRGB(230, 80, 80) or Color3.fromRGB(80, 130, 230)
		corpsH.Parent = helico
		local rotor = Instance.new("Part")
		rotor.Anchored = true
		rotor.CanCollide = false
		rotor.Size = Vector3.new(14, 0.2, 1)
		rotor.Color = Color3.fromRGB(50, 50, 55)
		rotor.CFrame = corpsH.CFrame * CFrame.new(0, 1.4, 0)
		rotor.Parent = helico
		helico.PrimaryPart = corpsH
		helico.Parent = ville
		local rayon = 90 + index * 20
		local angleH = math.random() * math.pi * 2
		local vitesse = (index == 1) and 0.15 or 0.11
		task.spawn(function()
			while helico.Parent do
				local delta = task.wait(0.05)
				angleH = angleH + vitesse * delta
				local pos = centre + Vector3.new(math.cos(angleH) * rayon, math.sin(angleH * 2) * 3, math.sin(angleH) * rayon)
				helico:PivotTo(CFrame.lookAt(pos, pos + Vector3.new(-math.sin(angleH), 0, math.cos(angleH))))
				rotor.CFrame = rotor.CFrame * CFrame.Angles(0, math.rad(720 * delta), 0)
			end
		end)
	end
end)

-- ============================================================ v4 : oiseaux et pigeons (feature 55)
task.spawn(function()
	for index = 1, 4 do
		local oiseau = Instance.new("Part")
		oiseau.Anchored = true
		oiseau.CanCollide = false
		oiseau.Size = Vector3.new(1.4, 0.5, 0.8)
		oiseau.Color = index % 2 == 0 and Color3.fromRGB(90, 90, 95) or Color3.fromRGB(150, 120, 90)
		oiseau.Parent = ville
		local angleO = math.random() * math.pi * 2
		local rayon = 40 + index * 12
		local altitude = 40 + index * 6
		task.spawn(function()
			while oiseau.Parent do
				local delta = task.wait(0.05)
				angleO = angleO + 0.3 * delta
				local pos = Vector3.new(math.cos(angleO) * rayon, altitude + math.sin(angleO * 3) * 2, math.sin(angleO) * rayon)
				oiseau.CFrame = CFrame.lookAt(pos, pos + Vector3.new(-math.sin(angleO), 0, math.cos(angleO)))
			end
		end)
	end
	for index = 1, 3 do
		local pigeon = creerVehicule(Color3.fromRGB(110, 110, 120), Vector3.new(0.6, 0.8, 0.9), false)
		pigeon.Parent = ville
		local xPigeon = -10 + index * 10
		deplacerEnBoucle(pigeon, CFrame.new(xPigeon, 0.9, 110), CFrame.new(xPigeon, 0.9, 140), 12 + index * 4, true)
	end
end)

-- ============================================================ v4 : PNJ qui entrent/sortent des batiments (feature 51)
task.spawn(function()
	while true do
		task.wait(6)
		local possedees = {}
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" and donnees.batiment then
				table.insert(possedees, donnees)
			end
		end
		if #possedees > 0 then
			local donnees = possedees[math.random(#possedees)]
			local pos = donnees.position
			local pnj = creerVehicule(Color3.fromRGB(200 + math.random(0, 50), 160 + math.random(0, 60), 120 + math.random(0, 80)), Vector3.new(0.9, 2.1, 0.9), false)
			pnj.Parent = ville
			local depart = CFrame.new(pos.X + math.random(-10, 10), 1.5, pos.Z + 20)
			local porte = CFrame.new(pos.X, 1.5, pos.Z + 15)
			pnj:PivotTo(depart)
			task.spawn(function()
				-- marche vers la porte puis disparait (entre chez lui)
				local valeur = Instance.new("CFrameValue")
				valeur.Value = depart
				valeur.Changed:Connect(function(nouvelle)
					pnj:PivotTo(nouvelle)
				end)
				local tw = TweenService:Create(valeur, TweenInfo.new(3, Enum.EasingStyle.Linear), {Value = porte})
				tw:Play()
				tw.Completed:Wait()
				for i = 1, 5 do
					pnj:PivotTo(porte * CFrame.new(0, (5 - i) * 0.4, 0))
					task.wait(0.1)
				end
				valeur:Destroy()
				pnj:Destroy()
			end)
		end
	end
end)

-- ============================================================ v4 : foules devant les batiments de haut niveau (feature 59)
local dossierFoules = Instance.new("Folder")
dossierFoules.Name = "Foules"
dossierFoules.Parent = ville
task.spawn(function()
	while true do
		dossierFoules:ClearAllChildren()
		local grandioses = {}
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" and (donnees.niveau or 1) >= 4 then
				table.insert(grandioses, donnees)
			end
		end
		for index, donnees in ipairs(grandioses) do
			if index > 6 then
				break
			end
			local pos = donnees.position
			for i = 1, 6 do
				local badaud = creerVehicule(Color3.fromRGB(180 + math.random(0, 70), 150 + math.random(0, 80), 130 + math.random(0, 100)), Vector3.new(0.8, 2, 0.8), false)
				badaud.Parent = dossierFoules
				badaud:PivotTo(CFrame.new(pos.X + math.random(-12, 12), 1.5, pos.Z + 17 + math.random(0, 4)))
			end
		end
		task.wait(30)
	end
end)

-- ============================================================ v4 : zones deserte et fantome, bonus de valorisation
-- La zone deserte monte en valeur : le multiplicateur est applique dans multiplicateurRevenu
-- (voir la section economique). Les parcelles fantomes sont a prix casse via le prompt d'achat.

-- ============================================================ v6 : terrains vides, construction libre et nouveaux quartiers

-- Lot visible sur un terrain vide : sol en herbe + panneau "A CONSTRUIRE"
function creerTerrainVide(donnees)
	if donnees.lotDecor then
		donnees.lotDecor:Destroy()
		donnees.lotDecor = nil
	end
	local modele = Instance.new("Model")
	modele.Name = "TerrainVide_" .. tostring(donnees.index)
	local pos = donnees.position
	local solLot = Instance.new("Part")
	solLot.Name = "SolLot"
	solLot.Anchored = true
	solLot.Size = Vector3.new(14, 0.4, 14)
	solLot.Color = Color3.fromRGB(125, 155, 80)
	solLot.Material = Enum.Material.Grass
	solLot.CFrame = CFrame.new(pos + Vector3.new(0, 1.2, 0))
	solLot.Parent = modele
	-- petite cloture en bois autour du lot
	for _, cote in ipairs({
		{Vector3.new(0, 0, -7), Vector3.new(14, 1, 0.5)},
		{Vector3.new(0, 0, 7), Vector3.new(14, 1, 0.5)},
		{Vector3.new(-7, 0, 0), Vector3.new(0.5, 1, 14)},
		{Vector3.new(7, 0, 0), Vector3.new(0.5, 1, 14)},
	}) do
		local barriere = Instance.new("Part")
		barriere.Anchored = true
		barriere.Size = cote[2]
		barriere.Color = Color3.fromRGB(160, 120, 75)
		barriere.Material = Enum.Material.Wood
		barriere.CFrame = CFrame.new(pos + Vector3.new(0, 1.9, 0) + cote[1])
		barriere.Parent = modele
	end
	-- panneau "terrain a construire"
	local poteau = Instance.new("Part")
	poteau.Anchored = true
	poteau.Size = Vector3.new(0.4, 5, 0.4)
	poteau.Color = Color3.fromRGB(120, 85, 50)
	poteau.Material = Enum.Material.Wood
	poteau.CFrame = CFrame.new(pos + Vector3.new(0, 3.5, 0))
	poteau.Parent = modele
	local panneau = Instance.new("BillboardGui")
	panneau.Size = UDim2.new(0, 190, 0, 60)
	panneau.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
	panneau.MaxDistance = 90
	panneau.Adornee = poteau
	panneau.Parent = poteau
	local etiquette = Instance.new("TextLabel")
	etiquette.Size = UDim2.new(1, 0, 1, 0)
	etiquette.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	etiquette.BackgroundTransparency = 0.15
	etiquette.TextColor3 = Color3.fromRGB(140, 235, 150)
	etiquette.TextSize = 14
	etiquette.Font = Enum.Font.GothamBold
	etiquette.TextWrapped = true
	etiquette.Text = "TERRAIN VIDE\nAppuie sur E pour construire !"
	etiquette.Parent = panneau
	modele.Parent = ville
	donnees.lotDecor = modele
end

-- Ouvre le menu de construction chez le client (menu Construire)
function ouvrirMenuConstruire(joueur, donnees)
	if donnees.etat ~= "possede" then
		return
	end
	if donnees.proprietaire ~= joueur and donnees.coproprietaire ~= joueur then
		return
	end
	if donnees.typeIndex ~= 19 then
		collecter(joueur, donnees)
		return
	end
	RemoteEffet:FireClient(joueur, "menuConstruire", donnees.index)
end

-- Remote Construire : catalogue des batiments + construction sur un terrain vide
RemoteConstruire.OnServerInvoke = function(joueur, action, indexParcelle, typeChoix)
	if action == "liste" then
		local liste = {}
		for i, t in ipairs(TYPES_BATIMENTS) do
			if i ~= 19 then
				table.insert(liste, {id = i, nom = t.nom, prix = t.prix, revenu = t.revenu})
			end
		end
		return {ok = true, liste = liste}
	elseif action == "construire" then
		local d = obtenirDonnees(joueur)
		if not d then
			return {ok = false, message = "Chargement de tes donnees... reessaie dans un instant !"}
		end
		local donnees = parcelles[tonumber(indexParcelle) or 0]
		if not donnees then
			return {ok = false, message = "Parcelle introuvable."}
		end
		if donnees.etat ~= "possede" then
			return {ok = false, message = "Tu dois d'abord acheter ce terrain !"}
		end
		if donnees.proprietaire ~= joueur and donnees.coproprietaire ~= joueur then
			return {ok = false, message = "Ce terrain n'est pas a toi !"}
		end
		if donnees.typeIndex ~= 19 then
			return {ok = false, message = "Il y a deja un batiment ici !"}
		end
		local t = TYPES_BATIMENTS[tonumber(typeChoix) or 0]
		if not t or tonumber(typeChoix) == 19 then
			return {ok = false, message = "Batiment inconnu."}
		end
		-- prix avec le marche et l'inflation du moment (comme prixActuel)
		local prix = math.floor(t.prix * etatMonde.marche.mult * etatMonde.inflation)
		if d.argent < prix then
			return {ok = false, message = "Pas assez d'argent pour " .. t.nom .. " (" .. formatMontant(prix) .. " $)"}
		end
		definirArgent(joueur, d.argent - prix)
		donnees.typeIndex = tonumber(typeChoix)
		donnees.niveau = 1
		donnees.investi = prix
		donnees.loyer = 0
		creerTerrainVide(donnees) -- nettoie l'ancien lot avant de batir
		if donnees.lotDecor then
			donnees.lotDecor:Destroy()
			donnees.lotDecor = nil
		end
		creerBatiment(donnees)
		jouerConstruction(donnees, t.phases == true)
		appliquerEtats(donnees)
		majPanneau(donnees)
		notifier(joueur, "Construction terminee : " .. t.nom .. " pour " .. formatMontant(prix) .. " $ !", true)
		-- statistiques, journal, XP, quete et trophees
		d.stats = d.stats or {}
		d.stats.totalDepense = (d.stats.totalDepense or 0) + prix
		if enregistrerJournal then
			enregistrerJournal(joueur, "Construction : " .. t.nom .. " (" .. formatMontant(prix) .. " $)")
		end
		-- v7 : contrats immobiliers (construction sur terrain vide)
		if avancerContrat then
			avancerContrat(joueur, d, "construire", 1)
		end
		if gagnerXP then
			gagnerXP(joueur, 15)
		end
		if d.quete and d.quete.type == "acheter" and not d.quete.faite and os.date("%j") == d.quete.jour then
			d.quete.progression = (d.quete.progression or 0) + 1
			if d.quete.progression >= d.quete.objectif then
				notifier(joueur, "Quete accomplie ! Ouvre le panneau Progression pour la reclamer.", true)
			end
		end
		if verifierTrophees then
			verifierTrophees(joueur)
		end
		return {ok = true, message = t.nom .. " construit !"}
	end
	return {ok = false, message = "Action inconnue."}
end

-- ============================================================ v6 : plateau est, route de liaison et 3 nouveaux quartiers
local plateauEst = creerPartie(Vector3.new(130, 2, 300), Vector3.new(215, -0.5, 0), Color3.fromRGB(110, 170, 85), Enum.Material.Grass)
plateauEst.Name = "PlateauEst"
-- routes du plateau (entre les quartiers) + route de liaison avec la ville
creerPartie(Vector3.new(126, 0.2, 10), Vector3.new(215, 0.2, -30), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
creerPartie(Vector3.new(126, 0.2, 10), Vector3.new(215, 0.2, 30), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
creerPartie(Vector3.new(16, 0.2, 12), Vector3.new(145, 0.2, 0), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)

-- 9 parcelles (indices 38 a 46) : x = 185 / 215 / 245, z = -60 / 0 / 60
-- Quartier Culturel (nord, z = -60) : Cinema, Musee, terrain a batir
creerParcelleAvancee(38, Vector3.new(185, 0, -60), {typeIndex = 24, socleCouleur = Color3.fromRGB(190, 150, 220)})
creerParcelleAvancee(39, Vector3.new(215, 0, -60), {typeIndex = 25, socleCouleur = Color3.fromRGB(190, 150, 220)})
creerParcelleAvancee(40, Vector3.new(245, 0, -60), {typeIndex = 19, socleCouleur = Color3.fromRGB(190, 150, 220)})
-- Quartier du Commerce (centre, z = 0) : Station-service, Pharmacie, Supermarche
creerParcelleAvancee(41, Vector3.new(185, 0, 0), {typeIndex = 21, socleCouleur = Color3.fromRGB(120, 200, 140)})
creerParcelleAvancee(42, Vector3.new(215, 0, 0), {typeIndex = 22, socleCouleur = Color3.fromRGB(120, 200, 140)})
creerParcelleAvancee(43, Vector3.new(245, 0, 0), {typeIndex = 23, socleCouleur = Color3.fromRGB(120, 200, 140)})
-- Quartier Village (sud, z = 60) : deux kiosques pas chers + un terrain a batir
creerParcelleAvancee(44, Vector3.new(185, 0, 60), {typeIndex = 20, socleCouleur = Color3.fromRGB(240, 200, 120)})
creerParcelleAvancee(45, Vector3.new(215, 0, 60), {typeIndex = 20, socleCouleur = Color3.fromRGB(240, 200, 120)})
creerParcelleAvancee(46, Vector3.new(245, 0, 60), {typeIndex = 19, socleCouleur = Color3.fromRGB(240, 200, 120)})

-- panneaux des 3 nouveaux quartiers
local QUARTIERS_EST = {
	{x = 160, z = -60, texte = "QUARTIER CULTUREL\nCinema 800k - Musee 1.5M $"},
	{x = 160, z = 0, texte = "QUARTIER DU COMMERCE\n90k - 350k $"},
	{x = 160, z = 60, texte = "QUARTIER VILLAGE\nPas cher : 400 $ - kiosques"},
}
for _, q in ipairs(QUARTIERS_EST) do
	local poteauQ = Instance.new("Part")
	poteauQ.Anchored = true
	poteauQ.Size = Vector3.new(1, 12, 1)
	poteauQ.Color = Color3.fromRGB(60, 60, 65)
	poteauQ.Material = Enum.Material.Metal
	poteauQ.CFrame = CFrame.new(q.x, 6, q.z)
	poteauQ.Parent = ville
	local panneauQ = Instance.new("BillboardGui")
	panneauQ.Size = UDim2.new(0, 260, 0, 80)
	panneauQ.StudsOffsetWorldSpace = Vector3.new(0, 8, 0)
	panneauQ.MaxDistance = 250
	panneauQ.AlwaysOnTop = false
	panneauQ.Adornee = poteauQ
	panneauQ.Parent = poteauQ
	local etiquetteQ = Instance.new("TextLabel")
	etiquetteQ.Size = UDim2.new(1, 0, 1, 0)
	etiquetteQ.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	etiquetteQ.BackgroundTransparency = 0.15
	etiquetteQ.TextColor3 = Color3.fromRGB(255, 215, 90)
	etiquetteQ.TextSize = 15
	etiquetteQ.Font = Enum.Font.GothamBold
	etiquetteQ.TextWrapped = true
	etiquetteQ.Text = q.texte
	etiquetteQ.Parent = panneauQ
end
-- fin v6

-- ============================================================ v7 : contrats immobiliers (missions)
local CONTRATS_MODELES = {
	{type = "collecter", objectif = 10, texte = "Collecte 10 loyers (appuie sur E devant tes batiments).", recompense = 8000, xp = 40},
	{type = "construire", objectif = 2, texte = "Construis 2 batiments sur des terrains vides (menu E).", recompense = 12000, xp = 50},
	{type = "niveau", objectif = 3, texte = "Ameliore un batiment jusqu'au niveau 3 (touche T).", recompense = 20000, xp = 70},
	{type = "collecter", objectif = 30, texte = "Collecte 30 loyers.", recompense = 30000, xp = 90},
	{type = "niveau", objectif = 5, texte = "Ameliore un batiment jusqu'au niveau 5.", recompense = 90000, xp = 150},
	{type = "richesse", objectif = 1000000, texte = "Atteins 1 000 000 $ en poche.", recompense = 60000, xp = 120},
}

-- progression des contrats : appele depuis collecter, ameliorer, RemoteConstruire
function avancerContrat(joueur, d, typeEvenement, montant)
	local c = d.contrats
	if not c or c.termine then
		return
	end
	local modele = CONTRATS_MODELES[c.numero]
	if not modele or c.fini then
		return
	end
	if modele.type == "richesse" then
		c.progression = d.argent or 0
		if c.progression >= modele.objectif then
			c.fini = true
			notifier(joueur, "CONTRAT TERMINE ! Reclame ta recompense dans le panneau Contrats.", true)
		end
	elseif modele.type == typeEvenement then
		if typeEvenement == "niveau" then
			c.progression = math.max(c.progression or 0, montant or 0)
		else
			c.progression = (c.progression or 0) + (montant or 0)
		end
		if c.progression >= modele.objectif then
			c.fini = true
			notifier(joueur, "CONTRAT TERMINE ! Reclame ta recompense dans le panneau Contrats.", true)
		end
	end
end

-- action "contrat" ajoutee au remote Progression (on enveloppe le handler existant)
local invokeProgressionOrigine = RemoteProgression.OnServerInvoke
RemoteProgression.OnServerInvoke = function(joueur, action, argument)
	if action == "contrat" then
		local d = obtenirDonnees(joueur)
		if not d then
			return {ok = false, message = "Erreur, reessaie dans un instant."}
		end
		local c = d.contrats or {numero = 0, progression = 0, fini = false, reclame = false, termine = false}
		d.contrats = c
		if argument == "accepter" then
			if c.termine then
				return {ok = false, message = "Tous les contrats sont deja termines, bravo !"}
			end
			if c.numero == 0 then
				c.numero = 1
				c.progression = 0
				c.fini = false
				c.reclame = false
			elseif c.fini and c.reclame and c.numero < #CONTRATS_MODELES then
				c.numero = c.numero + 1
				c.progression = 0
				c.fini = false
				c.reclame = false
			else
				return {ok = false, message = "Termine d'abord ton contrat actuel !"}
			end
			notifier(joueur, "Nouveau contrat : " .. CONTRATS_MODELES[c.numero].texte, true)
		elseif argument == "reclamer" then
			local modeleRec = CONTRATS_MODELES[c.numero]
			if not modeleRec or not c.fini or c.reclame then
				return {ok = false, message = "Rien a reclamer pour l'instant."}
			end
			c.reclame = true
			definirArgent(joueur, d.argent + modeleRec.recompense)
			if gagnerXP then
				gagnerXP(joueur, modeleRec.xp)
			end
			if enregistrerJournal then
				enregistrerJournal(joueur, "Contrat termine : +" .. formatMontant(modeleRec.recompense) .. " $")
			end
			if verifierTrophees then
				verifierTrophees(joueur)
			end
			notifier(joueur, "Contrat termine ! +" .. formatMontant(modeleRec.recompense) .. " $ et +" .. modeleRec.xp .. " XP", true)
			if c.numero >= #CONTRATS_MODELES then
				c.termine = true
				notifier(joueur, "INCROYABLE ! Tu as termine TOUS les contrats immobiliers !", true)
			end
		end
		local modele = CONTRATS_MODELES[c.numero]
		-- la progression "richesse" se met a jour en direct a chaque consultation
		if modele and modele.type == "richesse" and not c.fini then
			c.progression = d.argent or 0
			if c.progression >= modele.objectif then
				c.fini = true
				notifier(joueur, "CONTRAT TERMINE ! Reclame ta recompense dans le panneau Contrats.", true)
			end
		end
		return {
			ok = true,
			numero = c.numero,
			total = #CONTRATS_MODELES,
			texte = modele and modele.texte or "",
			objectif = modele and modele.objectif or 0,
			progression = c.progression or 0,
			recompense = modele and modele.recompense or 0,
			xp = modele and modele.xp or 0,
			type = modele and modele.type or nil,
			fini = c.fini or false,
			reclame = c.reclame or false,
			termine = c.termine or false,
		}
	end
	return invokeProgressionOrigine(joueur, action, argument)
end

-- ============================================================ v7 : quartier des loisirs (nord)
local plateauNord = creerPartie(Vector3.new(280, 2, 90), Vector3.new(0, -0.5, -200), Color3.fromRGB(120, 180, 100), Enum.Material.Grass)
plateauNord.Name = "PlateauNord"
-- route de liaison ville <-> quartier des loisirs
creerPartie(Vector3.new(14, 0.2, 12), Vector3.new(0, 0.2, -157), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)

-- 6 parcelles (indices 47 a 52) : Camping, Zoo, terrain, Aquaparc, Centre spatial, terrain
creerParcelleAvancee(47, Vector3.new(-105, 0, -200), {typeIndex = 26, socleCouleur = Color3.fromRGB(140, 200, 120)})
creerParcelleAvancee(48, Vector3.new(-63, 0, -200), {typeIndex = 27, socleCouleur = Color3.fromRGB(140, 200, 120)})
creerParcelleAvancee(49, Vector3.new(-21, 0, -200), {typeIndex = 19, socleCouleur = Color3.fromRGB(140, 200, 120)})
creerParcelleAvancee(50, Vector3.new(21, 0, -200), {typeIndex = 28, socleCouleur = Color3.fromRGB(140, 200, 120)})
creerParcelleAvancee(51, Vector3.new(63, 0, -200), {typeIndex = 29, socleCouleur = Color3.fromRGB(140, 200, 120)})
creerParcelleAvancee(52, Vector3.new(105, 0, -200), {typeIndex = 19, socleCouleur = Color3.fromRGB(140, 200, 120)})

-- panneau du quartier
local poteauLoisirs = Instance.new("Part")
poteauLoisirs.Anchored = true
poteauLoisirs.Size = Vector3.new(1, 12, 1)
poteauLoisirs.Color = Color3.fromRGB(60, 60, 65)
poteauLoisirs.Material = Enum.Material.Metal
poteauLoisirs.CFrame = CFrame.new(-135, 6, -200)
poteauLoisirs.Parent = ville
local panneauLoisirs = Instance.new("BillboardGui")
panneauLoisirs.Size = UDim2.new(0, 280, 0, 80)
panneauLoisirs.StudsOffsetWorldSpace = Vector3.new(0, 8, 0)
panneauLoisirs.MaxDistance = 250
panneauLoisirs.AlwaysOnTop = false
panneauLoisirs.Adornee = poteauLoisirs
panneauLoisirs.Parent = poteauLoisirs
local etiquetteLoisirs = Instance.new("TextLabel")
etiquetteLoisirs.Size = UDim2.new(1, 0, 1, 0)
etiquetteLoisirs.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
etiquetteLoisirs.BackgroundTransparency = 0.15
etiquetteLoisirs.TextColor3 = Color3.fromRGB(140, 235, 150)
etiquetteLoisirs.TextSize = 15
etiquetteLoisirs.Font = Enum.Font.GothamBold
etiquetteLoisirs.TextWrapped = true
etiquetteLoisirs.Text = "QUARTIER DES LOISIRS\nCamping - Zoo - Aquaparc - Centre spatial"
etiquetteLoisirs.Parent = panneauLoisirs

-- ============================================================ v7 : grande roue communautaire
etatMonde.grandeRoue = {finance = 0, objectif = 500000, terminee = false}
-- persistance : une seule sauvegarde mondiale quand le projet est finance
if magasin then
	pcall(function()
		if magasin:GetAsync("GrandeRoue_v1") then
			etatMonde.grandeRoue.finance = etatMonde.grandeRoue.objectif
			etatMonde.grandeRoue.terminee = true
		end
	end)
end

local centreRoue = Vector3.new(0, 22, -238)
local rayonRoue = 15
-- piliers et essieu
for dx = -1, 1, 2 do
	local pilier = Instance.new("Part")
	pilier.Anchored = true
	pilier.Size = Vector3.new(2, 22, 2)
	pilier.Color = Color3.fromRGB(90, 95, 105)
	pilier.Material = Enum.Material.Metal
	pilier.CFrame = CFrame.new(centreRoue + Vector3.new(dx * 8, -11, 0))
	pilier.Parent = ville
end
local essieu = Instance.new("Part")
essieu.Anchored = true
essieu.Shape = Enum.PartType.Cylinder
essieu.Size = Vector3.new(3, 4, 4)
essieu.Color = Color3.fromRGB(255, 200, 60)
essieu.Material = Enum.Material.Metal
essieu.CFrame = CFrame.new(centreRoue) * CFrame.Angles(0, 0, math.rad(90))
essieu.Parent = ville
-- 12 cabines
local cabinesRoue = {}
local COULEURS_CABINES = {
	Color3.fromRGB(235, 85, 85), Color3.fromRGB(250, 180, 70), Color3.fromRGB(120, 200, 110),
	Color3.fromRGB(90, 160, 230), Color3.fromRGB(180, 120, 220), Color3.fromRGB(250, 220, 120),
}
for i = 1, 12 do
	local cabine = Instance.new("Part")
	cabine.Anchored = true
	cabine.Size = Vector3.new(3, 3, 3)
	cabine.Color = COULEURS_CABINES[((i - 1) % #COULEURS_CABINES) + 1]
	cabine.Material = Enum.Material.SmoothPlastic
	cabine.Parent = ville
	table.insert(cabinesRoue, cabine)
end
local function placerCabines(angle)
	for i, cabine in ipairs(cabinesRoue) do
		local a = angle + (i - 1) * math.pi * 2 / #cabinesRoue
		cabine.CFrame = CFrame.new(centreRoue + Vector3.new(math.cos(a) * rayonRoue, math.sin(a) * rayonRoue, 0))
	end
end
placerCabines(0)
-- boite a dons + panneau d'avancement du projet
local boiteDon = Instance.new("Part")
boiteDon.Anchored = true
boiteDon.Size = Vector3.new(6, 4, 4)
boiteDon.Color = Color3.fromRGB(200, 60, 60)
boiteDon.Material = Enum.Material.SmoothPlastic
boiteDon.CFrame = CFrame.new(centreRoue + Vector3.new(18, -20, 8))
boiteDon.Parent = ville
local panneauRoue = Instance.new("BillboardGui")
panneauRoue.Size = UDim2.new(0, 300, 0, 90)
panneauRoue.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
panneauRoue.MaxDistance = 200
panneauRoue.AlwaysOnTop = false
panneauRoue.Adornee = boiteDon
panneauRoue.Parent = boiteDon
local texteRoue = Instance.new("TextLabel")
texteRoue.Size = UDim2.new(1, 0, 1, 0)
texteRoue.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
texteRoue.BackgroundTransparency = 0.15
texteRoue.TextColor3 = Color3.fromRGB(255, 215, 90)
texteRoue.TextSize = 15
texteRoue.Font = Enum.Font.GothamBold
texteRoue.TextWrapped = true
texteRoue.Parent = panneauRoue
local function majPanneauRoue()
	if etatMonde.grandeRoue.terminee then
		texteRoue.Text = "GRANDE ROUE EN MARCHE !\nTous les loyers +10 %"
	else
		texteRoue.Text = "PROJET URBAIN : GRANDE ROUE\nDons : " .. formatMontant(etatMonde.grandeRoue.finance) .. " / " .. formatMontant(etatMonde.grandeRoue.objectif) .. " $"
	end
end
majPanneauRoue()
local promptDon = Instance.new("ProximityPrompt")
promptDon.Name = "PromptDonRoue"
promptDon.ObjectText = "Projet urbain : GRANDE ROUE"
promptDon.ActionText = "Faire un don (10 000 $)"
promptDon.KeyboardKeyCode = Enum.KeyCode.E
promptDon.HoldDuration = 0
promptDon.MaxActivationDistance = 12
promptDon.RequiresLineOfSight = false
promptDon.Parent = boiteDon
promptDon.Triggered:Connect(function(joueur)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	if etatMonde.grandeRoue.terminee then
		notifier(joueur, "La Grande Roue est deja financee, profite du bonus de loyers !", false)
		return
	end
	if d.argent < 10000 then
		notifier(joueur, "Il te faut 10 000 $ pour faire un don au projet !", false)
		return
	end
	definirArgent(joueur, d.argent - 10000)
	etatMonde.grandeRoue.finance = etatMonde.grandeRoue.finance + 10000
	notifier(joueur, "Merci pour ton don ! Projet finance a " .. math.floor(100 * etatMonde.grandeRoue.finance / etatMonde.grandeRoue.objectif) .. " %", true)
	if enregistrerJournal then
		enregistrerJournal(joueur, "Don Grande Roue : 10 000 $")
	end
	majPanneauRoue()
	if etatMonde.grandeRoue.finance >= etatMonde.grandeRoue.objectif then
		etatMonde.grandeRoue.terminee = true
		majPanneauRoue()
		promptDon.Enabled = false
		for _, autre in ipairs(Players:GetPlayers()) do
			notifier(autre, "LA GRANDE ROUE EST FINANCEE ! Tous les loyers de la ville gagnent +10 % !", true)
			RemoteEffet:FireClient(autre, "feuartifice")
		end
		if magasin then
			pcall(function()
				magasin:SetAsync("GrandeRoue_v1", true)
			end)
		end
		if enregistrerJournal then
			enregistrerJournal(joueur, "Projet Grande Roue termine !")
		end
	end
end)
-- rotation de la roue une fois financee
task.spawn(function()
	local angleRoue = 0
	while true do
		task.wait(0.03)
		if etatMonde.grandeRoue.terminee then
			angleRoue = angleRoue + 0.02
			placerCabines(angleRoue)
		end
	end
end)
-- fin v7

-- ============================================================ v8 : quartiers Industriel et Aeroport
-- Quartier Industriel (nord-est) : usines et entrepots qui produisent des articles a vendre
local plateauIndustriel = creerPartie(Vector3.new(130, 2, 90), Vector3.new(215, -0.5, -200), Color3.fromRGB(125, 120, 115), Enum.Material.Concrete)
plateauIndustriel.Name = "PlateauIndustriel"
creerPartie(Vector3.new(16, 0.2, 12), Vector3.new(145, 0.2, -200), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
creerParcelleAvancee(53, Vector3.new(180, 0, -215), {typeIndex = 9, socleCouleur = Color3.fromRGB(140, 135, 130)})
creerParcelleAvancee(54, Vector3.new(215, 0, -215), {typeIndex = 9, socleCouleur = Color3.fromRGB(140, 135, 130)})
creerParcelleAvancee(55, Vector3.new(250, 0, -215), {typeIndex = 30, socleCouleur = Color3.fromRGB(140, 135, 130)})
creerParcelleAvancee(56, Vector3.new(180, 0, -180), {typeIndex = 9, socleCouleur = Color3.fromRGB(140, 135, 130)})
creerParcelleAvancee(57, Vector3.new(215, 0, -180), {typeIndex = 19, socleCouleur = Color3.fromRGB(140, 135, 130)})
creerParcelleAvancee(58, Vector3.new(250, 0, -180), {typeIndex = 30, socleCouleur = Color3.fromRGB(140, 135, 130)})

-- Quartier de l'Aeroport (sud-est) : hangar, tour de controle, concession de voitures
local plateauAeroport = creerPartie(Vector3.new(130, 2, 90), Vector3.new(215, -0.5, 200), Color3.fromRGB(150, 150, 160), Enum.Material.Concrete)
plateauAeroport.Name = "PlateauAeroport"
creerPartie(Vector3.new(130, 0.2, 10), Vector3.new(215, 0.2, 152), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
creerParcelleAvancee(59, Vector3.new(180, 0, 180), {typeIndex = 31, socleCouleur = Color3.fromRGB(170, 170, 180)})
creerParcelleAvancee(60, Vector3.new(215, 0, 180), {typeIndex = 32, socleCouleur = Color3.fromRGB(170, 170, 180)})
creerParcelleAvancee(61, Vector3.new(250, 0, 180), {typeIndex = 19, socleCouleur = Color3.fromRGB(170, 170, 180)})
creerParcelleAvancee(62, Vector3.new(180, 0, 225), {typeIndex = 33, socleCouleur = Color3.fromRGB(170, 170, 180)})
creerParcelleAvancee(63, Vector3.new(215, 0, 225), {typeIndex = 19, socleCouleur = Color3.fromRGB(170, 170, 180)})
creerParcelleAvancee(64, Vector3.new(250, 0, 225), {typeIndex = 19, socleCouleur = Color3.fromRGB(170, 170, 180)})

-- panneaux des deux nouveaux quartiers
for _, infoP in ipairs({
	{x = 150, z = -230, texte = "QUARTIER INDUSTRIEL\nUsines et entrepots : produisez et vendez !", couleur = Color3.fromRGB(250, 160, 60)},
	{x = 150, z = 230, texte = "QUARTIER DE L'AEROPORT\nHangar, tour de controle, concession", couleur = Color3.fromRGB(120, 190, 250)},
}) do
	local poteauV8 = Instance.new("Part")
	poteauV8.Anchored = true
	poteauV8.Size = Vector3.new(1, 12, 1)
	poteauV8.Color = Color3.fromRGB(60, 60, 65)
	poteauV8.Material = Enum.Material.Metal
	poteauV8.CFrame = CFrame.new(infoP.x, 6, infoP.z)
	poteauV8.Parent = ville
	local panneauV8 = Instance.new("BillboardGui")
	panneauV8.Size = UDim2.new(0, 280, 0, 80)
	panneauV8.StudsOffsetWorldSpace = Vector3.new(0, 8, 0)
	panneauV8.MaxDistance = 250
	panneauV8.AlwaysOnTop = false
	panneauV8.Adornee = poteauV8
	panneauV8.Parent = poteauV8
	local etiquetteV8 = Instance.new("TextLabel")
	etiquetteV8.Size = UDim2.new(1, 0, 1, 0)
	etiquetteV8.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	etiquetteV8.BackgroundTransparency = 0.15
	etiquetteV8.TextColor3 = infoP.couleur
	etiquetteV8.TextSize = 15
	etiquetteV8.Font = Enum.Font.GothamBold
	etiquetteV8.TextWrapped = true
	etiquetteV8.Text = infoP.texte
	etiquetteV8.Parent = panneauV8
end

-- ============================================================ v8 : production des usines et entrepots (produire puis vendre)
local PRIX_ARTICLE = 150
-- v10 : valeur d'un article selon le type d'usine
local function valeurArticleUsine(donnees)
	if donnees.typeIndex == 34 then
		return 400
	elseif donnees.typeIndex == 35 then
		return 800
	end
	return PRIX_ARTICLE
end

function creerPromptVente(donnees)
	if donnees.promptVente then
		donnees.promptVente:Destroy()
		donnees.promptVente = nil
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptVente"
	prompt.ObjectText = "Production"
	prompt.ActionText = "Vendre la production (0 article)"
	prompt.KeyboardKeyCode = Enum.KeyCode.R
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = donnees.socle
	prompt.Triggered:Connect(function(joueur)
		local d = obtenirDonnees(joueur)
		if not d then
			return
		end
		if donnees.etat ~= "possede" or (donnees.proprietaire ~= joueur and donnees.coproprietaire ~= joueur) then
			notifier(joueur, "Cette usine n'est pas a toi !", false)
			return
		end
		local stock = donnees.stock or 0
		if stock < 1 then
			notifier(joueur, "La production n'est pas prete, attends un peu !", false)
			return
		end
		local gain = stock * valeurArticleUsine(donnees) * (donnees.niveau or 1)
		donnees.stock = 0
		definirArgent(joueur, d.argent + gain)
		prompt.ActionText = "Vendre la production (0 article)"
		notifier(joueur, "Production vendue : " .. stock .. " articles pour " .. formatMontant(gain) .. " $ !", true)
		d.stats = d.stats or {}
		d.stats.totalCollecte = (d.stats.totalCollecte or 0) + gain
		if enregistrerJournal then
			enregistrerJournal(joueur, "Vente de production : +" .. formatMontant(gain) .. " $")
		end
		if gagnerXP then
			gagnerXP(joueur, 10)
		end
		if verifierTrophees then
			verifierTrophees(joueur)
		end
	end)
	donnees.promptVente = prompt
end

-- boucle de production : +1 article toutes les 8 s par usine/entrepot (max 60)
task.spawn(function()
	while true do
		task.wait(8)
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" and donnees.proprietaire and (donnees.typeIndex == 9 or donnees.typeIndex == 30 or donnees.typeIndex == 34 or donnees.typeIndex == 35) then
				donnees.stock = math.min((donnees.stock or 0) + 1, 60)
				if donnees.promptVente then
					donnees.promptVente.ActionText = "Vendre la production (" .. donnees.stock .. " articles - " .. formatMontant(donnees.stock * valeurArticleUsine(donnees) * (donnees.niveau or 1)) .. " $)"
				end
			end
		end
	end
end)

-- prompt de vente sur les usines deja construites au demarrage
for _, donnees in ipairs(parcelles) do
	if donnees.etat == "possede" and (donnees.typeIndex == 9 or donnees.typeIndex == 30 or donnees.typeIndex == 34 or donnees.typeIndex == 35) then
		creerPromptVente(donnees)
	end
end

-- ============================================================ v8 : le hangar offre une boutique d'avion (vente automatique)
function creerBoutiqueAvion(donnees)
	if donnees.boutiqueAvion then
		donnees.boutiqueAvion:Destroy()
		donnees.boutiqueAvion = nil
	end
	local modele = Instance.new("Model")
	modele.Name = "BoutiqueAvion_" .. tostring(donnees.index)
	local pos = donnees.position
	-- petit magasin devant le hangar
	local magasinPart = Instance.new("Part")
	magasinPart.Anchored = true
	magasinPart.Size = Vector3.new(8, 5, 6)
	magasinPart.Color = Color3.fromRGB(240, 200, 100)
	magasinPart.CFrame = CFrame.new(pos + Vector3.new(-14, 3.5, 10))
	magasinPart.Parent = modele
	local vitrine = Instance.new("Part")
	vitrine.Anchored = true
	vitrine.Size = Vector3.new(6, 2.5, 0.3)
	vitrine.Color = Color3.fromRGB(255, 230, 150)
	vitrine.Material = Enum.Material.Glass
	vitrine.CFrame = CFrame.new(pos + Vector3.new(-14, 3, 13.2))
	vitrine.Parent = modele
	local enseigne = Instance.new("Part")
	enseigne.Anchored = true
	enseigne.Size = Vector3.new(6, 1.2, 0.3)
	enseigne.Color = Color3.fromRGB(120, 255, 180)
	enseigne.Material = Enum.Material.Neon
	enseigne.CFrame = CFrame.new(pos + Vector3.new(-14, 6.6, 13.2))
	enseigne.Parent = modele
	-- avion expose sur le toit
	local avion = Instance.new("Part")
	avion.Anchored = true
	avion.Size = Vector3.new(2, 1.2, 5)
	avion.Color = Color3.fromRGB(240, 240, 250)
	avion.CFrame = CFrame.new(pos + Vector3.new(-14, 7.2, 10))
	avion.Parent = modele
	local ailes = Instance.new("Part")
	ailes.Anchored = true
	ailes.Size = Vector3.new(6, 0.3, 1.6)
	ailes.Color = Color3.fromRGB(240, 240, 250)
	ailes.CFrame = CFrame.new(pos + Vector3.new(-14, 7.2, 10))
	ailes.Parent = modele
	modele.Parent = ville
	donnees.boutiqueAvion = modele
end

-- toutes les 4 minutes, un client achete un avion dans chaque boutique de hangar
task.spawn(function()
	while true do
		task.wait(240)
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" and donnees.typeIndex == 31 and donnees.proprietaire then
				local dProp = donneesJoueurs[donnees.proprietaire.UserId]
				if dProp then
					local gain = 100000
					definirArgent(donnees.proprietaire, dProp.argent + gain)
					notifier(donnees.proprietaire, "Un client a achete un avion dans ta boutique : +" .. formatMontant(gain) .. " $ !", true)
					dProp.stats = dProp.stats or {}
					dProp.stats.totalCollecte = (dProp.stats.totalCollecte or 0) + gain
					if enregistrerJournal then
						enregistrerJournal(donnees.proprietaire, "Vente d'avion : +" .. formatMontant(gain) .. " $")
					end
				end
			end
		end
	end
end)

-- ============================================================ v8 : bourse immobiliere (actions sur les 10 quartiers)
local DISTRITS_BOURSE = {
	{nom = "Populaire", base = 500},
	{nom = "Affaires", base = 1500},
	{nom = "Premium", base = 4000},
	{nom = "Gratte-ciel", base = 10000},
	{nom = "Culturel", base = 6000},
	{nom = "Commerce", base = 5000},
	{nom = "Village", base = 800},
	{nom = "Loisirs", base = 7000},
	{nom = "Industriel", base = 2500},
	{nom = "Aeroport", base = 5500},
}
etatMonde.bourse = {prix = {}, avant = {}}
for i, dist in ipairs(DISTRITS_BOURSE) do
	etatMonde.bourse.prix[i] = dist.base
	etatMonde.bourse.avant[i] = dist.base
end
-- evolution des cours toutes les 10 s (marche aleatoire influencé par l'etat du marche)
task.spawn(function()
	while true do
		task.wait(10)
		for i, dist in ipairs(DISTRITS_BOURSE) do
			etatMonde.bourse.avant[i] = etatMonde.bourse.prix[i]
			local facteur = 0.97 + math.random() * 0.06 + ((etatMonde.marche.mult or 1) - 1) * 0.03
			local nouveau = etatMonde.bourse.prix[i] * facteur
			etatMonde.bourse.prix[i] = math.clamp(math.floor(nouveau), math.floor(dist.base * 0.3), math.floor(dist.base * 3))
		end
	end
end)
RemoteBourse.OnServerInvoke = function(joueur, action, argument1, argument2)
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	d.bourse = d.bourse or {}
	action = tostring(action or "")
	if action == "liste" then
		local liste = {}
		for i, dist in ipairs(DISTRITS_BOURSE) do
			local prix = etatMonde.bourse.prix[i]
			local avant = etatMonde.bourse.avant[i]
			local variation = avant > 0 and math.floor(100 * (prix - avant) / avant) or 0
			table.insert(liste, {nom = dist.nom, prix = prix, variation = variation, actions = (d.bourse[i] or {}).n or 0})
		end
		return {ok = true, liste = liste}
	elseif action == "acheter" then
		local i = tonumber(argument1) or 0
		local nombre = math.clamp(tonumber(argument2) or 0, 1, 500)
		local dist = DISTRITS_BOURSE[i]
		if not dist then
			return {ok = false, message = "Quartier inconnu."}
		end
		local cout = etatMonde.bourse.prix[i] * nombre
		if d.argent < cout then
			return {ok = false, message = "Pas assez d'argent (il te faut " .. formatMontant(cout) .. " $)"}
		end
		definirArgent(joueur, d.argent - cout)
		local position = d.bourse[i] or {n = 0, investi = 0}
		position.n = position.n + nombre
		position.investi = position.investi + cout
		d.bourse[i] = position
		if enregistrerJournal then
			enregistrerJournal(joueur, "Bourse : +" .. nombre .. " actions " .. dist.nom .. " (" .. formatMontant(cout) .. " $)")
		end
		return {ok = true, message = nombre .. " actions de " .. dist.nom .. " achetees !"}
	elseif action == "vendre" then
		local i = tonumber(argument1) or 0
		local dist = DISTRITS_BOURSE[i]
		if not dist then
			return {ok = false, message = "Quartier inconnu."}
		end
		local position = d.bourse[i]
		if not position or (position.n or 0) < 1 then
			return {ok = false, message = "Tu n'as pas d'actions sur ce quartier."}
		end
		local nombre = math.min(tonumber(argument2) or position.n, position.n)
		local gain = etatMonde.bourse.prix[i] * nombre
		definirArgent(joueur, d.argent + gain)
		position.investi = math.max(0, position.investi - math.floor(position.investi * nombre / position.n))
		position.n = position.n - nombre
		if position.n <= 0 then
			d.bourse[i] = nil
		end
		if enregistrerJournal then
			enregistrerJournal(joueur, "Bourse : vente " .. nombre .. " actions " .. dist.nom .. " (" .. formatMontant(gain) .. " $)")
		end
		return {ok = true, message = "Vendu " .. nombre .. " actions pour " .. formatMontant(gain) .. " $ !"}
	end
	return {ok = false, message = "Action inconnue."}
end

-- ============================================================ v8 : saisons completes (bonus, decor et evenements)
local SAISONS_ANNEE = {
	{nom = "Hiver", mois = {12, 1, 2}, bonus = 0.08, couleur = Color3.fromRGB(180, 220, 255)},
	{nom = "Printemps", mois = {3, 4, 5}, bonus = 0.05, couleur = Color3.fromRGB(150, 230, 130)},
	{nom = "Ete", mois = {6, 7, 8}, bonus = 0.12, couleur = Color3.fromRGB(255, 220, 100)},
	{nom = "Automne", mois = {9, 10, 11}, bonus = 0.06, couleur = Color3.fromRGB(240, 150, 60)},
}
local function saisonDuMois(mois)
	for _, saison in ipairs(SAISONS_ANNEE) do
		if table.find(saison.mois, mois) then
			return saison
		end
	end
	return SAISONS_ANNEE[1]
end
local saisonCourante = saisonDuMois(tonumber(os.date("*t").month) or 1)
etatMonde.saison = {nom = saisonCourante.nom, bonus = saisonCourante.bonus}
-- panneau de saison a l'entree de la ville
local poteauSaison = Instance.new("Part")
poteauSaison.Anchored = true
poteauSaison.Size = Vector3.new(1, 10, 1)
poteauSaison.Color = Color3.fromRGB(60, 60, 65)
poteauSaison.Material = Enum.Material.Metal
poteauSaison.CFrame = CFrame.new(0, 5, 138)
poteauSaison.Parent = ville
local panneauSaison = Instance.new("BillboardGui")
panneauSaison.Size = UDim2.new(0, 300, 0, 70)
panneauSaison.StudsOffsetWorldSpace = Vector3.new(0, 7, 0)
panneauSaison.MaxDistance = 200
panneauSaison.AlwaysOnTop = false
panneauSaison.Adornee = poteauSaison
panneauSaison.Parent = poteauSaison
local texteSaison = Instance.new("TextLabel")
texteSaison.Size = UDim2.new(1, 0, 1, 0)
texteSaison.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
texteSaison.BackgroundTransparency = 0.15
texteSaison.TextColor3 = saisonCourante.couleur
texteSaison.TextSize = 15
texteSaison.Font = Enum.Font.GothamBold
texteSaison.TextWrapped = true
texteSaison.Text = "SAISON : " .. string.upper(saisonCourante.nom) .. " (loyers +" .. math.floor(saisonCourante.bonus * 100) .. " %)"
texteSaison.Parent = panneauSaison
-- decor de saison autour de la place centrale
if saisonCourante.nom == "Hiver" then
	for i = 1, 3 do
		local bonhomme = Instance.new("Part")
		bonhomme.Anchored = true
		bonhomme.Shape = Enum.PartType.Ball
		bonhomme.Size = Vector3.new(4, 4, 4)
		bonhomme.Color = Color3.fromRGB(250, 250, 255)
		bonhomme.CFrame = CFrame.new(-80 + i * 70, 2, 130)
		bonhomme.Parent = ville
		local nez = Instance.new("Part")
		nez.Anchored = true
		nez.Size = Vector3.new(0.5, 0.5, 1.4)
		nez.Color = Color3.fromRGB(240, 130, 50)
		nez.CFrame = CFrame.new(-80 + i * 70, 3, 127.6)
		nez.Parent = ville
	end
elseif saisonCourante.nom == "Printemps" then
	for i = 1, 14 do
		local fleur = Instance.new("Part")
		fleur.Anchored = true
		fleur.Shape = Enum.PartType.Ball
		fleur.Size = Vector3.new(1, 1, 1)
		fleur.Color = Color3.fromHSV(math.random(), 0.7, 1)
		fleur.CFrame = CFrame.new(math.random(-100, 100), 0.8, math.random(95, 135))
		fleur.Parent = ville
	end
elseif saisonCourante.nom == "Ete" then
	for i = 1, 4 do
		local parasol = Instance.new("Part")
		parasol.Anchored = true
		parasol.Shape = Enum.PartType.Ball
		parasol.Size = Vector3.new(6, 1.4, 6)
		parasol.Color = Color3.fromRGB(250, 130, 130)
		parasol.CFrame = CFrame.new(-90 + i * 50, 4, 128)
		parasol.Parent = ville
		local pied = Instance.new("Part")
		pied.Anchored = true
		pied.Size = Vector3.new(0.4, 4, 0.4)
		pied.Color = Color3.fromRGB(150, 150, 160)
		pied.CFrame = CFrame.new(-90 + i * 50, 2, 128)
		pied.Parent = ville
	end
else
	for i = 1, 14 do
		local feuille = Instance.new("Part")
		feuille.Anchored = true
		feuille.Size = Vector3.new(1.2, 0.2, 1.6)
		feuille.Color = Color3.fromRGB(230 + math.random(0, 20), 120 + math.random(0, 60), 40)
		feuille.CFrame = CFrame.new(math.random(-100, 100), 0.4, math.random(95, 135)) * CFrame.Angles(0, math.random() * 3, 0)
		feuille.Parent = ville
	end
end
-- tresors de saison (citrouilles, cadeaux, fleurs magiques)
local function deposerTresorsSaison(nombre, couleur, montant, nomTresor)
	for i = 1, nombre do
		local tresor = Instance.new("Part")
		tresor.Anchored = true
		tresor.Shape = Enum.PartType.Ball
		tresor.Size = Vector3.new(2.2, 2.2, 2.2)
		tresor.Color = couleur
		tresor.Material = Enum.Material.Neon
		tresor.Name = nomTresor
		tresor.CFrame = CFrame.new(math.random(-130, 130), 1.5, math.random(-140, 130))
		tresor.Parent = ville
		local pris = false
		local connexion = tresor.Touched:Connect(function(toucheur)
			if pris then
				return
			end
			local perso = toucheur and toucheur.Parent
			local humain = perso and perso:FindFirstChildOfClass("Humanoid")
			if not humain then
				return
			end
			local joueur = Players:GetPlayerFromCharacter(perso)
			if not joueur then
				return
			end
			pris = true
			local dTresor = obtenirDonnees(joueur)
			if dTresor then
				definirArgent(joueur, dTresor.argent + montant)
				notifier(joueur, nomTresor .. " trouve : +" .. formatMontant(montant) .. " $ !", true)
				if gagnerXP then
					gagnerXP(joueur, 20)
				end
			end
			tresor:Destroy()
		end)
		game:GetService("Debris"):AddItem(tresor, 120)
	end
end
-- evenement de saison toutes les 4 minutes
task.spawn(function()
	while true do
		task.wait(240)
		local saison = saisonDuMois(tonumber(os.date("*t").month) or 1)
		if saison.nom == "Printemps" then
			etatMonde.evenementSaison = {mult = 1.15, expire = os.clock() + 120}
			deposerTresorsSaison(4, Color3.fromRGB(250, 150, 200), 4000, "Fleur magique")
			for _, j in ipairs(Players:GetPlayers()) do
				notifier(j, "PLUIE DE FLEURS ! Loyers +15 % pendant 2 min et des fleurs magiques apparaissent !", true)
			end
		elseif saison.nom == "Ete" then
			etatMonde.evenementSaison = {mult = 1.25, expire = os.clock() + 120}
			for _, j in ipairs(Players:GetPlayers()) do
				notifier(j, "VAGUE DE CHALEUR ! Tous les loyers +25 % pendant 2 min !", true)
			end
		elseif saison.nom == "Automne" then
			etatMonde.evenementSaison = {mult = 1.10, expire = os.clock() + 120}
			deposerTresorsSaison(5, Color3.fromRGB(240, 130, 30), 15000, "Citrouille d'Halloween")
			for _, j in ipairs(Players:GetPlayers()) do
				notifier(j, "NUIT D'HALLOWEEN ! Des citrouilles bonus apparaissent (+15 000 $) !", true)
			end
		else
			etatMonde.evenementSaison = {mult = 1.10, expire = os.clock() + 120}
			deposerTresorsSaison(5, Color3.fromRGB(120, 230, 140), 12000, "Cadeau de Noel")
			for _, j in ipairs(Players:GetPlayers()) do
				notifier(j, "MARCHE DE NOEL ! Des cadeaux caches apparaissent (+12 000 $) !", true)
			end
		end
	end
end)

-- ============================================================ v8 : taxi aerien (4 arrets)
local ARRETS_TAXI = {
	{pos = Vector3.new(30, 0.3, 125), nom = "Centre-ville"},
	{pos = Vector3.new(215, 0.3, -120), nom = "Plateau Est"},
	{pos = Vector3.new(0, 0.3, 235), nom = "Ile de Luxe"},
	{pos = Vector3.new(120, 0.3, -200), nom = "Quartier des Loisirs"},
}
local PRIX_TAXI = 500
for indexArret, arret in ipairs(ARRETS_TAXI) do
	local destination = ARRETS_TAXI[(indexArret % #ARRETS_TAXI) + 1]
	local pad = Instance.new("Part")
	pad.Anchored = true
	pad.Shape = Enum.PartType.Cylinder
	pad.Size = Vector3.new(1, 12, 12)
	pad.Color = Color3.fromRGB(80, 170, 90)
	pad.Material = Enum.Material.SmoothPlastic
	pad.CFrame = CFrame.new(arret.pos) * CFrame.Angles(0, 0, math.rad(90))
	pad.Name = "ArretTaxi_" .. arret.nom
	pad.Parent = ville
	-- petit helico stationne au-dessus de l'arret
	local helico = Instance.new("Part")
	helico.Anchored = true
	helico.Size = Vector3.new(4, 2, 6)
	helico.Color = Color3.fromRGB(250, 200, 60)
	helico.Material = Enum.Material.SmoothPlastic
	helico.CFrame = CFrame.new(arret.pos + Vector3.new(0, 6, 0))
	helico.Parent = ville
	local rotor = Instance.new("Part")
	rotor.Anchored = true
	rotor.Size = Vector3.new(10, 0.2, 0.6)
	rotor.Color = Color3.fromRGB(90, 90, 100)
	rotor.CFrame = CFrame.new(arret.pos + Vector3.new(0, 7.4, 0))
	rotor.Parent = ville
	local panneauTaxi = Instance.new("BillboardGui")
	panneauTaxi.Size = UDim2.new(0, 200, 0, 40)
	panneauTaxi.StudsOffsetWorldSpace = Vector3.new(0, 9, 0)
	panneauTaxi.MaxDistance = 120
	panneauTaxi.Adornee = pad
	panneauTaxi.Parent = pad
	local texteTaxi = Instance.new("TextLabel")
	texteTaxi.Size = UDim2.new(1, 0, 1, 0)
	texteTaxi.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	texteTaxi.BackgroundTransparency = 0.2
	texteTaxi.TextColor3 = Color3.fromRGB(255, 215, 90)
	texteTaxi.TextSize = 13
	texteTaxi.Font = Enum.Font.GothamBold
	texteTaxi.Text = "TAXI AERIEN -> " .. string.upper(destination.nom)
	texteTaxi.Parent = panneauTaxi
	local promptTaxi = Instance.new("ProximityPrompt")
	promptTaxi.Name = "PromptTaxi"
	promptTaxi.ObjectText = "Taxi aerien"
	promptTaxi.ActionText = "Voler vers " .. destination.nom .. " (" .. formatMontant(PRIX_TAXI) .. " $)"
	promptTaxi.KeyboardKeyCode = Enum.KeyCode.E
	promptTaxi.HoldDuration = 0
	promptTaxi.MaxActivationDistance = 10
	promptTaxi.RequiresLineOfSight = false
	promptTaxi.Parent = pad
	promptTaxi.Triggered:Connect(function(joueur)
		local d = obtenirDonnees(joueur)
		if not d then
			return
		end
		if d.argent < PRIX_TAXI then
			notifier(joueur, "Le taxi aerien coute " .. formatMontant(PRIX_TAXI) .. " $ !", false)
			return
		end
		definirArgent(joueur, d.argent - PRIX_TAXI)
		local perso = joueur.Character
		if perso and perso:FindFirstChild("HumanoidRootPart") then
			perso:PivotTo(CFrame.new(destination.pos + Vector3.new(0, 5, 0)))
			notifier(joueur, "Bienvenue a " .. destination.nom .. " !", true)
		end
	end)
end

-- ============================================================ v8 : clients PNJ qui payent dans les hotels
task.spawn(function()
	while true do
		task.wait(15)
		for _, donnees in ipairs(parcelles) do
			if donnees.etat == "possede" and donnees.typeIndex == 5 and donnees.batiment and donnees.proprietaire then
				local dProp = donneesJoueurs[donnees.proprietaire.UserId]
				if dProp then
					local pos = donnees.position
					local client = creerVehicule(Color3.fromRGB(200 + math.random(0, 50), 160 + math.random(0, 60), 120 + math.random(0, 80)), Vector3.new(0.9, 2.1, 0.9), false)
					client.Parent = ville
					local depart = CFrame.new(pos.X + math.random(-12, 12), 1.5, pos.Z + 26)
					local porte = CFrame.new(pos.X, 1.5, pos.Z + 16)
					client:PivotTo(depart)
					task.spawn(function()
						local valeur = Instance.new("CFrameValue")
						valeur.Value = depart
						valeur.Changed:Connect(function(nouvelle)
							client:PivotTo(nouvelle)
						end)
						local tw = TweenService:Create(valeur, TweenInfo.new(3, Enum.EasingStyle.Linear), {Value = porte})
						tw:Play()
						tw.Completed:Wait()
						-- le client paie sa chambre a l'arrivee
						local pourboire = 150 * (donnees.niveau or 1)
						definirArgent(donnees.proprietaire, dProp.argent + pourboire)
						if math.random(3) == 1 then
							notifier(donnees.proprietaire, "Un client vient de prendre une chambre : +" .. formatMontant(pourboire) .. " $", true)
						end
						dProp.stats = dProp.stats or {}
						dProp.stats.totalCollecte = (dProp.stats.totalCollecte or 0) + pourboire
						for i = 1, 5 do
							client:PivotTo(porte * CFrame.new(0, (5 - i) * 0.4, 0))
							task.wait(0.1)
						end
						valeur:Destroy()
						client:Destroy()
					end)
				end
			end
		end
	end
end)

-- ============================================================ v8 : remote Admin (panneau du code secret)
RemoteAdmin.OnServerInvoke = function(joueur, action)
	if not isAdmin(joueur) then
		return {ok = false, message = "Acces refuse."}
	end
	local d = obtenirDonnees(joueur)
	if not d then
		return {ok = false, message = "Erreur, reessaie dans un instant."}
	end
	if action == "argent" then
		definirArgent(joueur, d.argent + 100000000)
		if enregistrerJournal then
			enregistrerJournal(joueur, "ADMIN : +100 000 000 $")
		end
		return {ok = true, message = "+100 000 000 $ !"}
	elseif action == "reincarnation" then
		d.reincarnations = (d.reincarnations or 0) + 1
		if enregistrerJournal then
			enregistrerJournal(joueur, "ADMIN : +1 reincarnation")
		end
		return {ok = true, message = "+1 reincarnation !"}
	elseif action == "fete" then
		for _, autre in ipairs(Players:GetPlayers()) do
			RemoteEffet:FireClient(autre, "feuartifice")
			notifier(autre, "L'admin organise une fete !", true)
		end
		return {ok = true, message = "Fete lancee pour toute la ville !"}
	end
	return {ok = false, message = "Action inconnue."}
end
-- fin v8

-- ============================================================ v9 : rue des commercants (entreprises a acheter)
local ENTREPRISES = {
	{nom = "Boulangerie", prix = 25000, revenu = 400, couleur = Color3.fromRGB(235, 180, 120)},
	{nom = "Cafe", prix = 60000, revenu = 900, couleur = Color3.fromRGB(140, 95, 60)},
	{nom = "Salle de sport", prix = 150000, revenu = 2000, couleur = Color3.fromRGB(220, 90, 90)},
	{nom = "Salon de coiffure", prix = 300000, revenu = 3800, couleur = Color3.fromRGB(240, 130, 200)},
	{nom = "Garage auto", prix = 800000, revenu = 9000, couleur = Color3.fromRGB(110, 120, 135)},
}
local NIVEAU_ENTREPRISE_MAX = 5
local entreprisesModeles = {}

local function creerBoutiqueEntreprise(index, info)
	local modele = Instance.new("Model")
	modele.Name = "Entreprise_" .. info.nom
	local pos = Vector3.new(-80 + (index - 1) * 40, 0, 105)
	-- boutique
	local boutique = Instance.new("Part")
	boutique.Anchored = true
	boutique.Size = Vector3.new(14, 8, 10)
	boutique.Color = info.couleur
	boutique.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
	boutique.Parent = modele
	-- vitrine et porte
	local vitrine = Instance.new("Part")
	vitrine.Anchored = true
	vitrine.Size = Vector3.new(8, 3, 0.3)
	vitrine.Color = Color3.fromRGB(255, 230, 150)
	vitrine.Material = Enum.Material.Glass
	vitrine.CFrame = CFrame.new(pos + Vector3.new(0, 2.2, 5.15))
	vitrine.Parent = modele
	local porte = Instance.new("Part")
	porte.Anchored = true
	porte.Size = Vector3.new(2, 4, 0.3)
	porte.Color = Color3.fromRGB(80, 60, 45)
	porte.Material = Enum.Material.Wood
	porte.CFrame = CFrame.new(pos + Vector3.new(5, 2, 5.15))
	porte.Parent = modele
	-- enseigne
	local enseigne = Instance.new("Part")
	enseigne.Anchored = true
	enseigne.Size = Vector3.new(11, 1.4, 0.3)
	enseigne.Color = Color3.fromRGB(120, 255, 180)
	enseigne.Material = Enum.Material.Neon
	enseigne.CFrame = CFrame.new(pos + Vector3.new(0, 7, 5.2))
	enseigne.Parent = modele
	local panneauNom = Instance.new("BillboardGui")
	panneauNom.Size = UDim2.new(0, 220, 0, 60)
	panneauNom.StudsOffsetWorldSpace = Vector3.new(0, 6, 0)
	panneauNom.MaxDistance = 100
	panneauNom.Adornee = boutique
	panneauNom.Parent = boutique
	local etiquetteNom = Instance.new("TextLabel")
	etiquetteNom.Size = UDim2.new(1, 0, 1, 0)
	etiquetteNom.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	etiquetteNom.BackgroundTransparency = 0.15
	etiquetteNom.TextColor3 = Color3.fromRGB(255, 215, 90)
	etiquetteNom.TextSize = 15
	etiquetteNom.Font = Enum.Font.GothamBold
	etiquetteNom.TextWrapped = true
	etiquetteNom.Text = info.nom .. "\n" .. formatMontant(info.prix) .. " $ - " .. formatMontant(info.revenu) .. " $/min"
	etiquetteNom.Parent = panneauNom
	-- prompt achat / amelioration
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptEntreprise"
	prompt.ObjectText = info.nom
	prompt.ActionText = "Acheter (" .. formatMontant(info.prix) .. " $)"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = boutique
	prompt.Triggered:Connect(function(joueur)
		local d = obtenirDonnees(joueur)
		if not d then
			return
		end
		d.entreprises = d.entreprises or {}
		local possesion = d.entreprises[index]
		if possesion then
			if possesion.niveau >= NIVEAU_ENTREPRISE_MAX then
				notifier(joueur, "Ton " .. info.nom .. " est deja au niveau maximum !", false)
				return
			end
			local cout = math.floor(info.prix * 0.6 * possesion.niveau)
			if d.argent < cout then
				notifier(joueur, "Il te faut " .. formatMontant(cout) .. " $ pour ameliorer !", false)
				return
			end
			definirArgent(joueur, d.argent - cout)
			possesion.niveau = possesion.niveau + 1
			notifier(joueur, info.nom .. " ameliore au niveau " .. possesion.niveau .. " ! Revenu : " .. formatMontant(info.revenu * possesion.niveau) .. " $/min", true)
			if enregistrerJournal then
				enregistrerJournal(joueur, info.nom .. " niveau " .. possesion.niveau)
			end
			if gagnerXP then
				gagnerXP(joueur, 10)
			end
		else
			if d.argent < info.prix then
				notifier(joueur, "Il te faut " .. formatMontant(info.prix) .. " $ pour acheter ce " .. info.nom .. " !", false)
				return
			end
			definirArgent(joueur, d.argent - info.prix)
			d.entreprises[index] = {niveau = 1}
			notifier(joueur, "Tu possedes maintenant un " .. info.nom .. " ! Revenu passif : " .. formatMontant(info.revenu) .. " $/min", true)
			if enregistrerJournal then
				enregistrerJournal(joueur, "Achat entreprise : " .. info.nom)
			end
			if gagnerXP then
				gagnerXP(joueur, 20)
			end
			if verifierTrophees then
				verifierTrophees(joueur)
			end
		end
	end)
	modele.Parent = ville
	entreprisesModeles[index] = {modele = modele, prompt = prompt, pos = pos, info = info}
	return entreprisesModeles[index]
end

for index, info in ipairs(ENTREPRISES) do
	creerBoutiqueEntreprise(index, info)
end
-- panneau de la rue des commercants
local poteauCommercants = Instance.new("Part")
poteauCommercants.Anchored = true
poteauCommercants.Size = Vector3.new(1, 10, 1)
poteauCommercants.Color = Color3.fromRGB(60, 60, 65)
poteauCommercants.Material = Enum.Material.Metal
poteauCommercants.CFrame = CFrame.new(-110, 5, 105)
poteauCommercants.Parent = ville
local panneauCommercants = Instance.new("BillboardGui")
panneauCommercants.Size = UDim2.new(0, 260, 0, 60)
panneauCommercants.StudsOffsetWorldSpace = Vector3.new(0, 7, 0)
panneauCommercants.MaxDistance = 200
panneauCommercants.Adornee = poteauCommercants
panneauCommercants.Parent = poteauCommercants
local etiquetteCommercants = Instance.new("TextLabel")
etiquetteCommercants.Size = UDim2.new(1, 0, 1, 0)
etiquetteCommercants.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
etiquetteCommercants.BackgroundTransparency = 0.15
etiquetteCommercants.TextColor3 = Color3.fromRGB(140, 235, 150)
etiquetteCommercants.TextSize = 14
etiquetteCommercants.Font = Enum.Font.GothamBold
etiquetteCommercants.TextWrapped = true
etiquetteCommercants.Text = "RUE DES COMMERCANTS\nAchete une entreprise : revenu passif !"
etiquetteCommercants.Parent = panneauCommercants

-- revenu passif des entreprises : toutes les 60 s
task.spawn(function()
	while true do
		task.wait(60)
		for _, joueur in ipairs(Players:GetPlayers()) do
			local d = obtenirDonnees(joueur)
			if d and d.entreprises then
				local total = 0
				for index, possesion in pairs(d.entreprises) do
					local info = ENTREPRISES[tonumber(index)]
					if info and possesion.niveau then
						total = total + info.revenu * possesion.niveau
					end
				end
				if total > 0 then
					definirArgent(joueur, d.argent + total)
					if math.random(3) == 1 then
						notifier(joueur, "Tes entreprises rapportent : +" .. formatMontant(total) .. " $ !", true)
					end
					d.stats = d.stats or {}
					d.stats.totalCollecte = (d.stats.totalCollecte or 0) + total
				end
			end
		end
	end
end)

-- clients PNJ qui entrent dans les entreprises possedees
task.spawn(function()
	while true do
		task.wait(18)
		local possedees = {}
		for _, joueur in ipairs(Players:GetPlayers()) do
			local d = obtenirDonnees(joueur)
			if d and d.entreprises then
				for index in pairs(d.entreprises) do
					table.insert(possedees, tonumber(index))
				end
			end
		end
		if #possedees > 0 then
			local index = possedees[math.random(#possedees)]
			local boutique = entreprisesModeles[index]
			if boutique then
				local client = creerVehicule(Color3.fromRGB(200 + math.random(0, 50), 160 + math.random(0, 60), 120 + math.random(0, 80)), Vector3.new(0.9, 2.1, 0.9), false)
				client.Parent = ville
				local depart = CFrame.new(boutique.pos.X + math.random(-10, 10), 1.5, boutique.pos.Z + 16)
				local porte = CFrame.new(boutique.pos.X, 1.5, boutique.pos.Z + 6)
				client:PivotTo(depart)
				task.spawn(function()
					local valeur = Instance.new("CFrameValue")
					valeur.Value = depart
					valeur.Changed:Connect(function(nouvelle)
						client:PivotTo(nouvelle)
					end)
					local tw = TweenService:Create(valeur, TweenInfo.new(3, Enum.EasingStyle.Linear), {Value = porte})
					tw:Play()
					tw.Completed:Wait()
					for i = 1, 4 do
						client:PivotTo(porte * CFrame.new(0, (4 - i) * 0.5, 0))
						task.wait(0.1)
					end
					valeur:Destroy()
					client:Destroy()
				end)
			end
		end
	end
end)

-- ============================================================ v9 : peche au lac
local quaiPeche = creerPartie(Vector3.new(6, 0.5, 16), Vector3.new(70, 0.5, 143), Color3.fromRGB(150, 110, 70), Enum.Material.WoodPlanks)
quaiPeche.Name = "QuaiDePeche"
local panneauPeche = Instance.new("BillboardGui")
panneauPeche.Size = UDim2.new(0, 200, 0, 50)
panneauPeche.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
panneauPeche.MaxDistance = 100
panneauPeche.Adornee = quaiPeche
panneauPeche.Parent = quaiPeche
local textePeche = Instance.new("TextLabel")
textePeche.Size = UDim2.new(1, 0, 1, 0)
textePeche.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
textePeche.BackgroundTransparency = 0.2
textePeche.TextColor3 = Color3.fromRGB(140, 220, 255)
textePeche.TextSize = 14
textePeche.Font = Enum.Font.GothamBold
textePeche.Text = "QUAI DEPECHE\nJusqu'a 15 000 $ par prise !"
textePeche.Parent = panneauPeche
local promptPeche = Instance.new("ProximityPrompt")
promptPeche.Name = "PromptPeche"
promptPeche.ObjectText = "Peche"
promptPeche.ActionText = "Lancer la ligne"
promptPeche.KeyboardKeyCode = Enum.KeyCode.E
promptPeche.HoldDuration = 1
promptPeche.MaxActivationDistance = 10
promptPeche.RequiresLineOfSight = false
promptPeche.Parent = quaiPeche
promptPeche.Triggered:Connect(function(joueur)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	d.peche = d.peche or {dernier = 0, total = 0, record = 0}
	if os.clock() - (d.peche.dernier or 0) < 8 then
		notifier(joueur, "Les poissons reviennent... attends " .. math.ceil(8 - (os.clock() - d.peche.dernier)) .. " s !", false)
		return
	end
	d.peche.dernier = os.clock()
	notifier(joueur, "Tu lances la ligne...", true)
	task.delay(3, function()
		local dPeche = obtenirDonnees(joueur)
		if not dPeche then
			return
		end
		local tirage = math.random(100)
		local nom, gain
		if tirage <= 60 then
			nom, gain = "Petit poisson", 250
		elseif tirage <= 90 then
			nom, gain = "Poisson", 800
		elseif tirage <= 99 then
			nom, gain = "Gros poisson", 2500
		else
			nom, gain = "POISSON LEGENDAIRE", 15000
		end
		definirArgent(joueur, dPeche.argent + gain)
		dPeche.peche.total = (dPeche.peche.total or 0) + 1
		if gain > (dPeche.peche.record or 0) then
			dPeche.peche.record = gain
			notifier(joueur, "NOUVEAU RECORD : " .. nom .. " = " .. formatMontant(gain) .. " $ !", true)
		else
			notifier(joueur, "Tu attrapes un " .. nom .. " : +" .. formatMontant(gain) .. " $ !", true)
		end
		if gain >= 15000 and gagnerXP then
			gagnerXP(joueur, 50)
		end
		if enregistrerJournal then
			enregistrerJournal(joueur, "Peche : " .. nom .. " (" .. formatMontant(gain) .. " $)")
		end
	end)
end)

-- ============================================================ v9 : cristaux a miner dans le desert
task.spawn(function()
	while true do
		task.wait(90)
		for i = 1, 3 do
			local cristal = Instance.new("Part")
			cristal.Anchored = true
			cristal.Size = Vector3.new(1.6, 3.2, 1.6)
			cristal.Color = Color3.fromHSV(0.75 + math.random() * 0.15, 0.8, 1)
			cristal.Material = Enum.Material.Neon
			cristal.Name = "CristalDesert"
			cristal.CFrame = CFrame.new(math.random(-250, -165), 1.6, math.random(-70, 70)) * CFrame.Angles(0, math.random() * 3, 0)
			cristal.Parent = ville
			local valeur = math.random(3000, 8000)
			local pris = false
			cristal.Touched:Connect(function(toucheur)
				if pris then
					return
				end
				local perso = toucheur and toucheur.Parent
				local humain = perso and perso:FindFirstChildOfClass("Humanoid")
				if not humain then
					return
				end
				local joueur = Players:GetPlayerFromCharacter(perso)
				if not joueur then
					return
				end
				pris = true
				local dCristal = obtenirDonnees(joueur)
				if dCristal then
					definirArgent(joueur, dCristal.argent + valeur)
					notifier(joueur, "Cristal extrait : +" .. formatMontant(valeur) .. " $ !", true)
					if gagnerXP then
						gagnerXP(joueur, 15)
					end
					if enregistrerJournal then
						enregistrerJournal(joueur, "Cristal du desert : +" .. formatMontant(valeur) .. " $")
					end
				end
				cristal:Destroy()
			end)
			game:GetService("Debris"):AddItem(cristal, 120)
		end
	end
end)
-- fin v9

-- ============================================================ v10 : nouvelles usines du quartier industriel
creerParcelleAvancee(65, Vector3.new(180, 0, -163), {typeIndex = 34, socleCouleur = Color3.fromRGB(140, 135, 130)})
creerParcelleAvancee(66, Vector3.new(215, 0, -163), {typeIndex = 35, socleCouleur = Color3.fromRGB(140, 135, 130)})
creerParcelleAvancee(67, Vector3.new(250, 0, -163), {typeIndex = 35, socleCouleur = Color3.fromRGB(140, 135, 130)})

-- ============================================================ v10 : Ville Futura (3 reincarnations) et Colonia (5 reincarnations)
-- teleporteurs a acces restreint
local function creerPortailVille(position, destination, nomVille, reincarnationsRequises, couleur)
	local portail = Instance.new("Part")
	portail.Anchored = true
	portail.Size = Vector3.new(6, 1, 6)
	portail.Color = couleur
	portail.Material = Enum.Material.Neon
	portail.CFrame = CFrame.new(position)
	portail.Name = "Portail_" .. nomVille
	portail.Parent = ville
	local anneau = Instance.new("Part")
	anneau.Anchored = true
	anneau.Shape = Enum.PartType.Cylinder
	anneau.Size = Vector3.new(0.8, 7, 7)
	anneau.Color = couleur
	anneau.Material = Enum.Material.Neon
	anneau.Transparency = 0.4
	anneau.CFrame = CFrame.new(position + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(90))
	anneau.Parent = ville
	local panneauPortail = Instance.new("BillboardGui")
	panneauPortail.Size = UDim2.new(0, 240, 0, 60)
	panneauPortail.StudsOffsetWorldSpace = Vector3.new(0, 8, 0)
	panneauPortail.MaxDistance = 150
	panneauPortail.Adornee = portail
	panneauPortail.Parent = portail
	local textePortail = Instance.new("TextLabel")
	textePortail.Size = UDim2.new(1, 0, 1, 0)
	textePortail.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	textePortail.BackgroundTransparency = 0.15
	textePortail.TextColor3 = couleur
	textePortail.TextSize = 14
	textePortail.Font = Enum.Font.GothamBold
	textePortail.TextWrapped = true
	textePortail.Text = "PORTAIL : " .. string.upper(nomVille) .. "\n" .. reincarnationsRequises .. " reincarnations requises"
	textePortail.Parent = panneauPortail
	local promptPortail = Instance.new("ProximityPrompt")
	promptPortail.Name = "PromptPortail"
	promptPortail.ObjectText = "Portail vers " .. nomVille
	promptPortail.ActionText = "Voyager vers " .. nomVille
	promptPortail.KeyboardKeyCode = Enum.KeyCode.E
	promptPortail.HoldDuration = 0
	promptPortail.MaxActivationDistance = 10
	promptPortail.RequiresLineOfSight = false
	promptPortail.Parent = portail
	promptPortail.Triggered:Connect(function(joueur)
		local d = obtenirDonnees(joueur)
		if not d then
			return
		end
		if (d.reincarnations or 0) < reincarnationsRequises and not isAdmin(joueur) then
			notifier(joueur, nomVille .. " se debloque apres " .. reincarnationsRequises .. " reincarnations (tu en as " .. (d.reincarnations or 0) .. ") !", false)
			return
		end
		local perso = joueur.Character
		if perso and perso:FindFirstChild("HumanoidRootPart") then
			perso:PivotTo(CFrame.new(destination + Vector3.new(0, 5, 0)))
			notifier(joueur, "Bienvenue a " .. nomVille .. " !", true)
		end
	end)
end

-- Ville Futura : plateforme flottante high-tech a l'ouest, y = 60
local plateformeFutura = creerPartie(Vector3.new(130, 2, 130), Vector3.new(-260, 59, 0), Color3.fromRGB(90, 100, 130), Enum.Material.Metal)
plateformeFutura.Name = "VilleFutura"
-- decor neon de Futura
for _, pilier in ipairs({{-320, -55}, {-200, -55}, {-320, 55}, {-200, 55}}) do
	local tour = Instance.new("Part")
	tour.Anchored = true
	tour.Size = Vector3.new(3, 26, 3)
	tour.Color = Color3.fromRGB(120, 255, 240)
	tour.Material = Enum.Material.Neon
	tour.CFrame = CFrame.new(pilier[1], 73, pilier[2])
	tour.Parent = ville
end
creerPortailVille(Vector3.new(14, 0.3, 120), Vector3.new(-260, 60, 60), "Ville Futura", 3, Color3.fromRGB(120, 255, 240))
creerPortailVille(Vector3.new(-260, 60.3, 58), Vector3.new(0, 0, 120), "Centre-ville", 0, Color3.fromRGB(120, 255, 240))
creerParcelleAvancee(68, Vector3.new(-290, 60, -30), {typeIndex = 15, villeFutura = true, socleCouleur = Color3.fromRGB(120, 255, 240)})
creerParcelleAvancee(69, Vector3.new(-230, 60, -30), {typeIndex = 16, villeFutura = true, socleCouleur = Color3.fromRGB(120, 255, 240)})
creerParcelleAvancee(70, Vector3.new(-260, 60, 30), {typeIndex = 19, villeFutura = true, socleCouleur = Color3.fromRGB(120, 255, 240)})

-- Colonia : cite spatiale au loin, y = 100
local plateformeColonia = creerPartie(Vector3.new(130, 2, 130), Vector3.new(320, 99, -320), Color3.fromRGB(60, 60, 90), Enum.Material.Slate)
plateformeColonia.Name = "VilleColonia"
-- decor : dome et etoiles
local domeColonia = Instance.new("Part")
domeColonia.Anchored = true
domeColonia.Shape = Enum.PartType.Ball
domeColonia.Size = Vector3.new(30, 30, 30)
domeColonia.Color = Color3.fromRGB(150, 150, 255)
domeColonia.Material = Enum.Material.Glass
domeColonia.Transparency = 0.6
domeColonia.CFrame = CFrame.new(320, 108, -380)
domeColonia.Parent = ville
for i = 1, 30 do
	local etoile = Instance.new("Part")
	etoile.Anchored = true
	etoile.CanCollide = false
	etoile.Shape = Enum.PartType.Ball
	etoile.Size = Vector3.new(0.8, 0.8, 0.8)
	etoile.Color = Color3.fromRGB(255, 255, 220)
	etoile.Material = Enum.Material.Neon
	etoile.CFrame = CFrame.new(math.random(260, 380), math.random(120, 170), math.random(-380, -260))
	etoile.Parent = ville
end
creerPortailVille(Vector3.new(-14, 0.3, 120), Vector3.new(320, 100, -266), "Colonia", 5, Color3.fromRGB(180, 160, 255))
creerPortailVille(Vector3.new(320, 100.3, -268), Vector3.new(0, 0, 120), "Centre-ville", 0, Color3.fromRGB(180, 160, 255))
creerParcelleAvancee(71, Vector3.new(290, 100, -290), {typeIndex = 16, villeColonia = true, socleCouleur = Color3.fromRGB(180, 160, 255)})
creerParcelleAvancee(72, Vector3.new(350, 100, -290), {typeIndex = 17, villeColonia = true, socleCouleur = Color3.fromRGB(180, 160, 255)})
creerParcelleAvancee(73, Vector3.new(290, 100, -350), {typeIndex = 15, villeColonia = true, socleCouleur = Color3.fromRGB(180, 160, 255)})
creerParcelleAvancee(74, Vector3.new(350, 100, -350), {typeIndex = 19, villeColonia = true, socleCouleur = Color3.fromRGB(180, 160, 255)})

-- ============================================================ v10 : nouvelles commandes admin
local invokeAdminOrigine = RemoteAdmin.OnServerInvoke
RemoteAdmin.OnServerInvoke = function(joueur, action)
	if isAdmin(joueur) then
		local d = obtenirDonnees(joueur)
		if d then
			if action == "boost" then
				d.boostFin = os.clock() + 600
				notifier(joueur, "ADMIN : boost x2 pendant 10 minutes !", true)
				return {ok = true, message = "Boost x2 pendant 10 min !"}
			elseif action == "usines" then
				local remplies = 0
				for _, donnees in ipairs(parcelles) do
					if donnees.etat == "possede" and donnees.proprietaire == joueur
						and (donnees.typeIndex == 9 or donnees.typeIndex == 30 or donnees.typeIndex == 34 or donnees.typeIndex == 35) then
						donnees.stock = 60
						remplies = remplies + 1
						if donnees.promptVente then
							donnees.promptVente.ActionText = "Vendre la production (60 articles - " .. formatMontant(60 * valeurArticleUsine(donnees) * (donnees.niveau or 1)) .. " $)"
						end
					end
				end
				return {ok = true, message = remplies .. " usines remplies a 60 articles !"}
			elseif action == "bourse" then
				for i = 1, #DISTRITS_BOURSE do
					etatMonde.bourse.prix[i] = math.min(math.floor(etatMonde.bourse.prix[i] * 1.2), math.floor(DISTRITS_BOURSE[i].base * 3))
				end
				return {ok = true, message = "Tous les cours de la bourse montent de 20 % !"}
			elseif action == "cristaux" then
				for i = 1, 10 do
					local cristal = Instance.new("Part")
					cristal.Anchored = true
					cristal.Size = Vector3.new(1.6, 3.2, 1.6)
					cristal.Color = Color3.fromHSV(0.75 + math.random() * 0.15, 0.8, 1)
					cristal.Material = Enum.Material.Neon
					cristal.Name = "CristalDesert"
					cristal.CFrame = CFrame.new(math.random(-250, -165), 1.6, math.random(-70, 70)) * CFrame.Angles(0, math.random() * 3, 0)
					cristal.Parent = ville
					local valeurC = math.random(3000, 8000)
					local prisC = false
					cristal.Touched:Connect(function(toucheur)
						if prisC then
							return
						end
						local persoC = toucheur and toucheur.Parent
						local humainC = persoC and persoC:FindFirstChildOfClass("Humanoid")
						if not humainC then
							return
						end
						local joueurC = Players:GetPlayerFromCharacter(persoC)
						if not joueurC then
							return
						end
						prisC = true
						local dC = obtenirDonnees(joueurC)
						if dC then
							definirArgent(joueurC, dC.argent + valeurC)
							notifier(joueurC, "Cristal extrait : +" .. formatMontant(valeurC) .. " $ !", true)
						end
						cristal:Destroy()
					end)
					game:GetService("Debris"):AddItem(cristal, 180)
				end
				return {ok = true, message = "10 cristaux apparaissent dans le desert !"}
			elseif action == "cycle" then
				local lighting = game:GetService("Lighting")
				if lighting.ClockTime > 6 and lighting.ClockTime < 18 then
					lighting.ClockTime = 21
					return {ok = true, message = "Nuit installee !"}
				else
					lighting.ClockTime = 12
					return {ok = true, message = "Jour installe !"}
				end
			end
		end
	end
	return invokeAdminOrigine(joueur, action)
end
-- fin v10

-- ============================================================ v11 : centre d'affaires, agents immobiliers, objectifs, meteorites
-- Note : les types 36 a 39 sont declares dans TYPES_BATIMENTS et decorees dans decorerBatiment.

-- 1) AGENTS IMMOBILIERS : embauche des agents qui encaissent les loyers automatiquement
local AGENTS_MODELES = {
	{nom = "Stagiaire", prix = 25000, intervalle = 45},
	{nom = "Agent junior", prix = 150000, intervalle = 30},
	{nom = "Courtier d'elite", prix = 600000, intervalle = 15},
}

local function compterBatiments(joueur, niveauMin)
	local total = 0
	for _, donnees in ipairs(parcelles) do
		if donnees.etat == "possede" and donnees.proprietaire == joueur
			and donnees.typeIndex and donnees.typeIndex >= 1
			and (not niveauMin or (donnees.niveau or 1) >= niveauMin) then
			total = total + 1
		end
	end
	return total
end

-- 2) OBJECTIFS DE PROGRESSION : 10 objectifs avec recompenses reclamerales
local OBJECTIFS = {
	{nom = "Premiere acquisition", desc = "Acheter ton premier batiment", recompense = 5000, xp = 25,
		verif = function(d) return (d.stats.totalDepense or 0) > 0 end},
	{nom = "Premiere fortune", desc = "Collecter 10 000 $ de loyers", recompense = 10000, xp = 30,
		verif = function(d) return (d.stats.totalCollecte or 0) >= 10000 end},
	{nom = "Petit patrimoine", desc = "Posseder 5 batiments", recompense = 20000, xp = 40,
		verif = function(d, joueur) return compterBatiments(joueur) >= 5 end},
	{nom = "Millionnaire", desc = "Atteindre 1 000 000 $", recompense = 50000, xp = 60,
		verif = function(d) return (d.argent or 0) >= 1000000 end},
	{nom = "En pleine croissance", desc = "Ameliorer un batiment au niveau 5", recompense = 30000, xp = 50,
		verif = function(d, joueur) return compterBatiments(joueur, 5) >= 1 end},
	{nom = "Marchand habile", desc = "Revendre un batiment", recompense = 15000, xp = 30,
		verif = function(d) return (d.stats.totalRevente or 0) > 0 or #(d.historiqueVentes or {}) >= 1 end},
	{nom = "Investisseur en bourse", desc = "Acheter une action en bourse", recompense = 25000, xp = 40,
		verif = function(d)
			for _, a in pairs(d.bourse or {}) do
				if (a.n or 0) > 0 then
					return true
				end
			end
			return false
		end},
	{nom = "Homme d'affaires", desc = "Terminer un contrat immobilier", recompense = 60000, xp = 80,
		verif = function(d)
			local c = d.contrats or {}
			return (c.numero or 0) >= 1 and (c.fini or c.termine)
		end},
	{nom = "Pecheur confirme", desc = "Attraper 10 poissons", recompense = 30000, xp = 40,
		verif = function(d) return ((d.peche or {}).total or 0) >= 10 end},
	{nom = "Magnat de l'immobilier", desc = "Atteindre 10 000 000 $", recompense = 200000, xp = 150,
		verif = function(d) return (d.argent or 0) >= 10000000 end},
}

local function verifierObjectifs(joueur)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	d.objectifs = d.objectifs or {}
	for i, modele in ipairs(OBJECTIFS) do
		if not d.objectifs[i] and modele.verif(d, joueur) then
			d.objectifs[i] = "pret"
			notifier(joueur, "Objectif accompli : " .. modele.nom .. " ! Reclame " .. formatMontant(modele.recompense) .. " $ dans le panneau Objectifs.", true)
		end
	end
end

-- boucle qui verifie les objectifs toutes les 5 secondes
task.spawn(function()
	while true do
		task.wait(5)
		for _, joueur in ipairs(Players:GetPlayers()) do
			verifierObjectifs(joueur)
		end
	end
end)

-- boucle des agents : encaissent les loyers prets a leur rythme
task.spawn(function()
	while true do
		task.wait(5)
		for _, joueur in ipairs(Players:GetPlayers()) do
			local d = obtenirDonnees(joueur)
			if d and d.agents then
				local total = 0
				local nbCollectes = 0
				for i, modele in ipairs(AGENTS_MODELES) do
					if d.agents[i] then
						d.agentsDernier = d.agentsDernier or {}
						if os.clock() - (d.agentsDernier[i] or 0) >= modele.intervalle then
							d.agentsDernier[i] = os.clock()
							for _, donnees in ipairs(parcelles) do
								if donnees.etat == "possede" and donnees.proprietaire == joueur and (donnees.loyer or 0) >= 1 then
									local montant = math.floor(donnees.loyer)
									donnees.loyer = donnees.loyer - montant
									total = total + montant
									nbCollectes = nbCollectes + 1
								end
							end
						end
					end
				end
				if total > 0 then
					definirArgent(joueur, d.argent + total)
					d.stats.totalCollecte = (d.stats.totalCollecte or 0) + total
					notifier(joueur, "Tes agents ont encaisse " .. nbCollectes .. " loyer(s) : +" .. formatMontant(total) .. " $ !", true)
				end
			end
		end
	end
end)

-- action "agents" et "objectifs" ajoutees au remote Progression
local invokeProgressionV10 = RemoteProgression.OnServerInvoke
RemoteProgression.OnServerInvoke = function(joueur, action, argument)
	if action == "agents" then
		local d = obtenirDonnees(joueur)
		if not d then
			return {ok = false, message = "Erreur, reessaie dans un instant."}
		end
		d.agents = d.agents or {}
		if argument then
			local idx = tonumber(argument)
			local modele = idx and AGENTS_MODELES[idx]
			if not modele then
				return {ok = false, message = "Agent inconnu."}
			end
			if d.agents[idx] then
				return {ok = false, message = "Tu possedes deja cet agent !"}
			end
			if (d.argent or 0) < modele.prix then
				return {ok = false, message = "Il te manque " .. formatMontant(modele.prix - d.argent) .. " $ !"}
			end
			definirArgent(joueur, d.argent - modele.prix)
			d.agents[idx] = true
			d.agentsDernier = d.agentsDernier or {}
			d.agentsDernier[idx] = os.clock()
			if enregistrerJournal then
				enregistrerJournal(joueur, "Agent embauche : " .. modele.nom)
			end
			return {ok = true, message = modele.nom .. " embauche ! Il encaisse tes loyers toutes les " .. modele.intervalle .. " s."}
		end
		local liste = {}
		for i, modele in ipairs(AGENTS_MODELES) do
			table.insert(liste, {nom = modele.nom, prix = modele.prix, intervalle = modele.intervalle, possede = d.agents[i] == true})
		end
		return {ok = true, agents = liste}
	elseif action == "objectifs" then
		local d = obtenirDonnees(joueur)
		if not d then
			return {ok = false, message = "Erreur, reessaie dans un instant."}
		end
		d.objectifs = d.objectifs or {}
		if argument then
			local idx = tonumber(argument)
			local modele = idx and OBJECTIFS[idx]
			if not modele then
				return {ok = false, message = "Objectif inconnu."}
			end
			if d.objectifs[idx] == "reclame" then
				return {ok = false, message = "Recompense deja reclamee !"}
			end
			if d.objectifs[idx] ~= "pret" then
				return {ok = false, message = "Objectif pas encore accompli !"}
			end
			d.objectifs[idx] = "reclame"
			definirArgent(joueur, d.argent + modele.recompense)
			if gagnerXP then
				gagnerXP(joueur, modele.xp)
			end
			if enregistrerJournal then
				enregistrerJournal(joueur, "Objectif reclame : " .. modele.nom)
			end
			return {ok = true, message = "+" .. formatMontant(modele.recompense) .. " $ (+" .. modele.xp .. " XP) !"}
		end
		verifierObjectifs(joueur)
		local liste = {}
		for i, modele in ipairs(OBJECTIFS) do
			table.insert(liste, {nom = modele.nom, desc = modele.desc, recompense = modele.recompense, etat = d.objectifs[i] or "encours"})
		end
		return {ok = true, objectifs = liste}
	end
	return invokeProgressionV10(joueur, action, argument)
end

-- 3) PLUIE DE METEORITES : evenement collectif toutes les 6 minutes
local TweenServiceMeteores = game:GetService("TweenService")
local function notifierTout(texte)
	for _, joueur in ipairs(Players:GetPlayers()) do
		notifier(joueur, texte, true)
	end
end

local function lancerPluieMeteores()
	if #Players:GetPlayers() == 0 then
		return
	end
	notifierTout("Une pluie de meteorites traverse le ciel ! Attrape-les avant qu'elles ne s'evanouissent !")
	for i = 1, 6 do
		task.spawn(function()
			local x = math.random(-140, 270)
			local z = math.random(-230, 240)
			local valeur = math.random(2000, 9000)
			local meteore = Instance.new("Part")
			meteore.Name = "Meteore"
			meteore.Anchored = true
			meteore.CanCollide = false
			meteore.Size = Vector3.new(2.4, 2.4, 2.4)
			meteore.Color = Color3.fromRGB(255, math.random(110, 170), 60)
			meteore.Material = Enum.Material.Neon
			meteore.Shape = Enum.PartType.Ball
			meteore.CFrame = CFrame.new(x, 180, z)
			meteore.Parent = ville
			local lumiere = Instance.new("PointLight")
			lumiere.Color = Color3.fromRGB(255, 150, 60)
			lumiere.Range = 18
			lumiere.Brightness = 3
			lumiere.Parent = meteore
			local duree = math.random(4, 7)
			TweenServiceMeteores:Create(meteore, TweenInfo.new(duree, Enum.EasingStyle.Linear), {CFrame = CFrame.new(x, 2, z)}):Play()
			local attrape = false
			meteore.Touched:Connect(function(toucheur)
				if attrape then
					return
				end
				local perso = toucheur and toucheur.Parent
				local humain = perso and perso:FindFirstChildOfClass("Humanoid")
				if not humain then
					return
				end
				local joueur = Players:GetPlayerFromCharacter(perso)
				if not joueur then
					return
				end
				attrape = true
				local d = obtenirDonnees(joueur)
				if d then
					definirArgent(joueur, d.argent + valeur)
					if gagnerXP then
						gagnerXP(joueur, 25)
					end
					notifier(joueur, "Meteore attrape : +" .. formatMontant(valeur) .. " $ (+25 XP) !", true)
				end
				meteore:Destroy()
			end)
			game:GetService("Debris"):AddItem(meteore, duree + 20)
		end)
		task.wait(0.6)
	end
end

task.spawn(function()
	while true do
		task.wait(360)
		lancerPluieMeteores()
	end
end)

-- 4) BANDEAU D'ACTUALITES ECONOMIQUES : le serveur fait tourner les gros titres
local ACTUS_ECO = {
	"Le marche immobilier flambe : les vendeurs se frottent les mains !",
	"La bourse des quartiers ouvre : une action bien placee vaut mieux qu'un matelas.",
	"Le maire annonce la construction du Centre d'affaires a l'est de la ville.",
	"Rumeur : une pluie de meteorites est prevue dans le secteur...",
	"Les loyers du quartier des Loisirs explosent grace a la Grande Roue.",
	"Les touristes se ruent sur la ville : bon moment pour collectionner !",
	"Le desert attire les prospecteurs : les cristaux valent de l'or.",
	"L'aeroport recrute : la boutique d'avion rapporte gros aux investisseurs.",
	"Les usines tournent a plein regime : la production se vend cher.",
	"Conseil du jour : embauche un agent immobilier pour encaisser a ta place !",
}
task.spawn(function()
	local indexActu = 0
	while true do
		task.wait(45)
		indexActu = indexActu % #ACTUS_ECO + 1
		actusDuMoment = ACTUS_ECO[indexActu]
	end
end)

-- 5) CENTRE D'AFFAIRES : esplanade a l'est avec les 4 nouveaux batiments (parcelles 75 a 78)
local plateauAffaires = creerPartie(Vector3.new(120, 2, 90), Vector3.new(330, -0.5, 0), Color3.fromRGB(72, 80, 98), Enum.Material.Concrete)
plateauAffaires.Name = "PlateauAffaires"
creerPartie(Vector3.new(120, 0.2, 12), Vector3.new(330, 0.2, 50), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
-- bordures neon de l'esplanade
for _, cote in ipairs({{-60, 0}, {60, 0}}) do
	creerPartie(Vector3.new(1, 1.2, 90), Vector3.new(330 + cote[1], 1.2, cote[2]), Color3.fromRGB(120, 180, 255), Enum.Material.Neon)
end
for _, cote in ipairs({{-45, 0}, {45, 0}}) do
	creerPartie(Vector3.new(120, 1.2, 1), Vector3.new(330, 1.2, cote[2] + cote[1]), Color3.fromRGB(120, 180, 255), Enum.Material.Neon)
end
-- statues decoratives de taureaux (symbole de la bourse)
for i = -1, 1, 2 do
	local socleStatue = creerPartie(Vector3.new(4, 1, 4), Vector3.new(330 + i * 40, 1.5, 55), Color3.fromRGB(100, 105, 120), Enum.Material.Marble)
	creerPartie(Vector3.new(2.2, 2.6, 4.4), Vector3.new(330 + i * 40, 3.3, 55), Color3.fromRGB(190, 150, 70), Enum.Material.Metal)
	socleStatue.Name = "SocleStatue"
end
creerParcelleAvancee(75, Vector3.new(310, 0, -30), {typeIndex = 36, socleCouleur = Color3.fromRGB(150, 170, 210)})
creerParcelleAvancee(76, Vector3.new(310, 0, 30), {typeIndex = 19, socleCouleur = Color3.fromRGB(150, 170, 210)})
creerParcelleAvancee(77, Vector3.new(350, 0, -30), {typeIndex = 37, socleCouleur = Color3.fromRGB(150, 170, 210)})
creerParcelleAvancee(78, Vector3.new(350, 0, 30), {typeIndex = 39, socleCouleur = Color3.fromRGB(150, 170, 210)})

-- teleporteurs ville <-> centre d'affaires
creerTeleporteur(Vector3.new(0, 0.4, 95), Vector3.new(330, 4, 55), "Aller au Centre d'affaires", Color3.fromRGB(120, 180, 255))
creerTeleporteur(Vector3.new(330, 0.4, 58), Vector3.new(0, 4, 90), "Retour en ville", Color3.fromRGB(120, 180, 255))

-- 6) nouvelles commandes admin : meteore, agents, objectifs
local invokeAdminV10 = RemoteAdmin.OnServerInvoke
RemoteAdmin.OnServerInvoke = function(joueur, action)
	if isAdmin(joueur) then
		local d = obtenirDonnees(joueur)
		if d then
			if action == "meteore" then
				lancerPluieMeteores()
				return {ok = true, message = "Pluie de meteorites lancee !"}
			elseif action == "agents" then
				d.agents = d.agents or {}
				d.agentsDernier = d.agentsDernier or {}
				for i in ipairs(AGENTS_MODELES) do
					d.agents[i] = true
					d.agentsDernier[i] = 0
				end
				return {ok = true, message = "Les 3 agents immobiliers sont embauches gratuitement !"}
			elseif action == "objectifs" then
				d.objectifs = d.objectifs or {}
				local marques = 0
				for i in ipairs(OBJECTIFS) do
					if not d.objectifs[i] then
						d.objectifs[i] = "pret"
						marques = marques + 1
					end
				end
				return {ok = true, message = marques .. " objectifs marques comme accomplis !"}
			end
		end
	end
	return invokeAdminV10(joueur, action)
end
-- fin v11

-- ============================================================ v12 : circuit de course, marche noir, cirque, dividendes, vote de la ville

-- 1) CIRCUIT DE COURSE : 5 checkpoints + retour a la ligne de depart
local POS_CHECKPOINTS = {
	Vector3.new(-125, 1, -60),
	Vector3.new(-125, 1, 40),
	Vector3.new(0, 1, 92),
	Vector3.new(125, 1, 40),
	Vector3.new(125, 1, -60),
}
local POSITION_DEPART = Vector3.new(0, 1, -110)
local coursesEnCours = {}

-- ligne de depart / arrivee
local ligneDepart = Instance.new("Part")
ligneDepart.Name = "LigneDepart"
ligneDepart.Anchored = true
ligneDepart.Size = Vector3.new(14, 0.3, 6)
ligneDepart.Color = Color3.fromRGB(240, 240, 240)
ligneDepart.Material = Enum.Material.Neon
ligneDepart.CFrame = CFrame.new(POSITION_DEPART + Vector3.new(0, 0.2, 0))
ligneDepart.Parent = ville

local portique = Instance.new("Part")
portique.Anchored = true
portique.Size = Vector3.new(1, 10, 1)
portique.Color = Color3.fromRGB(220, 60, 60)
portique.Material = Enum.Material.Metal
portique.CFrame = CFrame.new(POSITION_DEPART + Vector3.new(0, 5, -3))
portique.Parent = ville
local banniereDepart = Instance.new("Part")
banniereDepart.Anchored = true
banniereDepart.Size = Vector3.new(10, 2.4, 0.3)
banniereDepart.Color = Color3.fromRGB(50, 200, 90)
banniereDepart.Material = Enum.Material.Neon
banniereDepart.CFrame = CFrame.new(POSITION_DEPART + Vector3.new(0, 9, -3))
banniereDepart.Parent = ville

local promptDepart = Instance.new("ProximityPrompt")
promptDepart.ObjectText = "Circuit de course"
promptDepart.ActionText = "Commencer la course (E)"
promptDepart.KeyboardKeyCode = Enum.KeyCode.E
promptDepart.HoldDuration = 0.3
promptDepart.MaxActivationDistance = 10
promptDepart.RequiresLineOfSight = false
promptDepart.Parent = ligneDepart

-- checkpoints neon
for i, pos in ipairs(POS_CHECKPOINTS) do
	local cp = Instance.new("Part")
	cp.Name = "Checkpoint" .. i
	cp.Anchored = true
	cp.CanCollide = false
	cp.Size = Vector3.new(10, 6, 1)
	cp.Color = Color3.fromRGB(255, 200, 60)
	cp.Material = Enum.Material.Neon
	cp.Transparency = 0.45
	cp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
	cp.Parent = ville
	local numero = Instance.new("BillboardGui")
	numero.Size = UDim2.new(0, 60, 0, 40)
	numero.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
	numero.AlwaysOnTop = true
	numero.Adornee = cp
	numero.Parent = cp
	local texte = Instance.new("TextLabel")
	texte.Size = UDim2.new(1, 0, 1, 0)
	texte.BackgroundTransparency = 1
	texte.TextColor3 = Color3.fromRGB(255, 220, 90)
	texte.TextSize = 22
	texte.Font = Enum.Font.GothamBold
	texte.Text = "CP " .. i
	texte.Parent = numero
	cp.Touched:Connect(function(toucheur)
		local perso = toucheur and toucheur.Parent
		local joueur = perso and Players:GetPlayerFromCharacter(perso)
		if not joueur then
			return
		end
		local etat = coursesEnCours[joueur.UserId]
		if etat and etat.etape == i then
			etat.etape = i + 1
			if etat.etape > #POS_CHECKPOINTS then
				notifier(joueur, "Dernier checkpoint ! Sprint jusqu'a la ligne de depart !", true)
			else
				notifier(joueur, "Checkpoint " .. i .. "/" .. #POS_CHECKPOINTS .. " ! Continue !", true)
			end
		end
	end)
end

promptDepart.Triggered:Connect(function(joueur)
	local etat = coursesEnCours[joueur.UserId]
	if etat then
		if etat.etape > #POS_CHECKPOINTS then
			local temps = os.clock() - etat.debut
			coursesEnCours[joueur.UserId] = nil
			local d = obtenirDonnees(joueur)
			if d then
				d.course = d.course or {meilleur = 0, courses = 0}
				d.course.courses = (d.course.courses or 0) + 1
				local recompense
				if temps < 60 then
					recompense = 25000
				elseif temps < 90 then
					recompense = 15000
				else
					recompense = 8000
				end
				if (d.course.meilleur or 0) == 0 or temps < d.course.meilleur then
					d.course.meilleur = math.floor(temps)
					recompense = recompense + 10000
					notifier(joueur, "NOUVEAU RECORD ! Course en " .. string.format("%.1f", temps) .. " s : +" .. formatMontant(recompense) .. " $ (+40 XP) !", true)
				else
					notifier(joueur, "Course terminee en " .. string.format("%.1f", temps) .. " s : +" .. formatMontant(recompense) .. " $ (+40 XP) !", true)
				end
				definirArgent(joueur, d.argent + recompense)
				if gagnerXP then
					gagnerXP(joueur, 40)
				end
				if enregistrerJournal then
					enregistrerJournal(joueur, "Course : " .. string.format("%.1f", temps) .. " s")
				end
			end
		else
			notifier(joueur, "Course deja en cours ! Checkpoint suivant : " .. etat.etape .. "/" .. #POS_CHECKPOINTS .. ".", false)
		end
		return
	end
	coursesEnCours[joueur.UserId] = {etape = 1, debut = os.clock()}
	notifier(joueur, "Course lancee ! File au checkpoint 1, a l'ouest de la ville !", true)
end)

-- abandon automatique apres 4 minutes
task.spawn(function()
	while true do
		task.wait(15)
		for userId, etat in pairs(coursesEnCours) do
			if os.clock() - etat.debut > 240 then
				coursesEnCours[userId] = nil
				local joueur = Players:GetPlayerByUserId(userId)
				if joueur then
					notifier(joueur, "Course abandonnee (trop lente). Reviens tenter ta chance !", false)
				end
			end
		end
	end
end)

-- 2) MARCHE NOIR : un receleur vend des objets rares dans sa ruelle
local STAND_NOIR = Vector3.new(-128, 0, 100)
local ruelleNoire = Instance.new("Model")
ruelleNoire.Name = "MarcheNoir"
ruelleNoire.Parent = ville
local solNoir = Instance.new("Part")
solNoir.Anchored = true
solNoir.Size = Vector3.new(16, 0.4, 12)
solNoir.Color = Color3.fromRGB(35, 35, 40)
solNoir.Material = Enum.Material.Slate
solNoir.CFrame = CFrame.new(STAND_NOIR + Vector3.new(0, 0.2, 0))
solNoir.Parent = ruelleNoire
local comptoir = Instance.new("Part")
comptoir.Anchored = true
comptoir.Size = Vector3.new(10, 3, 2)
comptoir.Color = Color3.fromRGB(70, 55, 45)
comptoir.Material = Enum.Material.Wood
comptoir.CFrame = CFrame.new(STAND_NOIR + Vector3.new(0, 1.9, -3))
comptoir.Parent = ruelleNoire
local toitNoir = Instance.new("Part")
toitNoir.Anchored = true
toitNoir.Size = Vector3.new(12, 0.4, 7)
toitNoir.Color = Color3.fromRGB(50, 30, 60)
toitNoir.Material = Enum.Material.Fabric
toitNoir.CFrame = CFrame.new(STAND_NOIR + Vector3.new(0, 6, -1))
toitNoir.Parent = ruelleNoire
for i = -1, 1, 2 do
	local poteau = Instance.new("Part")
	poteau.Anchored = true
	poteau.Size = Vector3.new(0.5, 6, 0.5)
	poteau.Color = Color3.fromRGB(60, 45, 40)
	poteau.Material = Enum.Material.Wood
	poteau.CFrame = CFrame.new(STAND_NOIR + Vector3.new(i * 5.5, 3, 2))
	poteau.Parent = ruelleNoire
end
local lanterne = Instance.new("Part")
lanterne.Anchored = true
lanterne.Size = Vector3.new(1, 1, 1)
lanterne.Color = Color3.fromRGB(180, 80, 255)
lanterne.Material = Enum.Material.Neon
lanterne.CFrame = CFrame.new(STAND_NOIR + Vector3.new(0, 5.2, 1.5))
lanterne.Parent = ruelleNoire
local enseigneNoire = Instance.new("BillboardGui")
enseigneNoire.Size = UDim2.new(0, 180, 0, 40)
enseigneNoire.StudsOffsetWorldSpace = Vector3.new(0, 8, 0)
enseigneNoire.AlwaysOnTop = true
enseigneNoire.Adornee = lanterne
enseigneNoire.Parent = lanterne
local texteNoir = Instance.new("TextLabel")
texteNoir.Size = UDim2.new(1, 0, 1, 0)
texteNoir.BackgroundTransparency = 1
texteNoir.TextColor3 = Color3.fromRGB(200, 120, 255)
texteNoir.TextSize = 16
texteNoir.Font = Enum.Font.GothamBold
texteNoir.Text = "MARCHE NOIR (chuchote, c'est secret)"
texteNoir.Parent = enseigneNoire

local OBJETS_NOIRS = {
	{cle = "aimant", nom = "Aimant a loyers", prix = 100000, desc = "Encaisse un loyer pour toi chaque minute, pour toujours."},
	{cle = "montre", nom = "Montre doree", prix = 250000, desc = "+5 % de loyer sur TOUS tes batiments, pour toujours."},
	{cle = "coffre", nom = "Coffre mysterieux", prix = 75000, desc = "Un pari ! Contient entre 10 000 $ et 200 000 $. A rejouer !"},
}

local function acheterMarcheNoir(joueur, modele)
	local d = obtenirDonnees(joueur)
	if not d then
		return
	end
	d.marcheNoir = d.marcheNoir or {}
	if modele.cle ~= "coffre" and d.marcheNoir[modele.cle] then
		notifier(joueur, "Tu possedes deja : " .. modele.nom .. " !", false)
		return
	end
	if (d.argent or 0) < modele.prix then
		notifier(joueur, "Il te manque " .. formatMontant(modele.prix - d.argent) .. " $ ... reviens plus riche !", false)
		return
	end
	definirArgent(joueur, d.argent - modele.prix)
	if modele.cle == "aimant" then
		d.marcheNoir.aimant = true
		notifier(joueur, "Aimant a loyers achete ! Il encaisse un loyer pour toi chaque minute.", true)
		if enregistrerJournal then
			enregistrerJournal(joueur, "Marche noir : Aimant a loyers")
		end
	elseif modele.cle == "montre" then
		d.marcheNoir.montre = true
		notifier(joueur, "Montre doree achetee ! +5 % de loyer sur tous tes batiments, pour toujours !", true)
		if enregistrerJournal then
			enregistrerJournal(joueur, "Marche noir : Montre doree")
		end
	elseif modele.cle == "coffre" then
		local gain = math.random(10000, 200000)
		definirArgent(joueur, obtenirDonnees(joueur).argent + gain)
		if gain >= 100000 then
			notifier(joueur, "JACKPOT ! Le coffre contenait " .. formatMontant(gain) .. " $ !", true)
		else
			notifier(joueur, "Le coffre contenait " .. formatMontant(gain) .. " $. Rejoue, la chance tourne !", gain >= 75000)
		end
		if enregistrerJournal then
			enregistrerJournal(joueur, "Marche noir : coffre ouvert (" .. formatMontant(gain) .. " $)")
		end
	end
end

for i, modeleNoir in ipairs(OBJETS_NOIRS) do
	local etale = Instance.new("Part")
	etale.Anchored = true
	etale.Size = Vector3.new(2.6, 1.6, 2)
	etale.Color = i == 1 and Color3.fromRGB(120, 160, 255) or (i == 2 and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(180, 90, 255))
	etale.Material = Enum.Material.Neon
	etale.CFrame = CFrame.new(STAND_NOIR + Vector3.new(-3.4 + (i - 1) * 3.4, 4.2, -3))
	etale.Parent = ruelleNoire
	local fiche = Instance.new("BillboardGui")
	fiche.Size = UDim2.new(0, 150, 0, 64)
	fiche.StudsOffsetWorldSpace = Vector3.new(0, 2.4, 0)
	fiche.AlwaysOnTop = true
	fiche.Adornee = etale
	fiche.Parent = etale
	local texteFiche = Instance.new("TextLabel")
	texteFiche.Size = UDim2.new(1, 0, 1, 0)
	texteFiche.BackgroundTransparency = 1
	texteFiche.TextColor3 = Color3.fromRGB(235, 235, 245)
	texteFiche.TextSize = 11
	texteFiche.Font = Enum.Font.Gotham
	texteFiche.TextWrapped = true
	texteFiche.Text = modeleNoir.nom .. "\n" .. formatMontant(modeleNoir.prix) .. " $"
	texteFiche.Parent = fiche
	local promptNoir = Instance.new("ProximityPrompt")
	promptNoir.ObjectText = modeleNoir.nom
	promptNoir.ActionText = "Acheter (" .. formatMontant(modeleNoir.prix) .. " $)"
	promptNoir.KeyboardKeyCode = Enum.KeyCode.E
	promptNoir.HoldDuration = 0.4
	promptNoir.MaxActivationDistance = 9
	promptNoir.RequiresLineOfSight = false
	promptNoir.Parent = etale
	promptNoir.Triggered:Connect(function(joueur)
		acheterMarcheNoir(joueur, modeleNoir)
	end)
end

-- boucle de l'aimant a loyers : encaisse un loyer par minute
task.spawn(function()
	while true do
		task.wait(60)
		for _, joueur in ipairs(Players:GetPlayers()) do
			local d = obtenirDonnees(joueur)
			if d and d.marcheNoir and d.marcheNoir.aimant then
				for _, donnees in ipairs(parcelles) do
					if donnees.etat == "possede" and donnees.proprietaire == joueur and (donnees.loyer or 0) >= 1 then
						local montant = math.floor(donnees.loyer)
						donnees.loyer = donnees.loyer - montant
						definirArgent(joueur, obtenirDonnees(joueur).argent + montant)
						d.stats.totalCollecte = (d.stats.totalCollecte or 0) + montant
						notifier(joueur, "Aimant a loyers : +" .. formatMontant(montant) .. " $ collectes a distance !", true)
						break
					end
				end
			end
		end
	end
end)

-- 3) CIRQUE ITINERANT : s'installe dans un quartier au hasard (+25 % de loyer, 3 min)
local function installerCirque()
	if #Players:GetPlayers() == 0 then
		return
	end
	local district = DISTRITS_BOURSE[math.random(#DISTRITS_BOURSE)].nom
	local cible = nil
	for _, donnees in ipairs(parcelles) do
		if quartiersParIndex(donnees.index) == district then
			cible = donnees
			break
		end
	end
	if not cible then
		return
	end
	if etatMonde.cirque and etatMonde.cirque.modele then
		etatMonde.cirque.modele:Destroy()
	end
	local positionCirque = cible.position + Vector3.new(27, 0, 27)
	local modeleCirque = Instance.new("Model")
	modeleCirque.Name = "Cirque"
	local tente = Instance.new("Part")
	tente.Anchored = true
	tente.Shape = Enum.PartType.Cylinder
	tente.Size = Vector3.new(14, 18, 18)
	tente.Color = Color3.fromRGB(220, 60, 60)
	tente.Material = Enum.Material.Fabric
	tente.CFrame = CFrame.new(positionCirque + Vector3.new(0, 7, 0)) * CFrame.Angles(0, 0, math.rad(90))
	tente.Parent = modeleCirque
	local sommet = Instance.new("Part")
	sommet.Anchored = true
	sommet.Shape = Enum.PartType.Ball
	sommet.Size = Vector3.new(3, 3, 3)
	sommet.Color = Color3.fromRGB(250, 220, 90)
	sommet.Material = Enum.Material.Neon
	sommet.CFrame = CFrame.new(positionCirque + Vector3.new(0, 15, 0))
	sommet.Parent = modeleCirque
	local mat = Instance.new("Part")
	mat.Anchored = true
	mat.Size = Vector3.new(20, 0.3, 20)
	mat.Color = Color3.fromRGB(240, 230, 200)
	mat.Material = Enum.Material.Fabric
	mat.CFrame = CFrame.new(positionCirque + Vector3.new(0, 0.2, 0))
	mat.Parent = modeleCirque
	local enseigneCirque = Instance.new("BillboardGui")
	enseigneCirque.Size = UDim2.new(0, 170, 0, 36)
	enseigneCirque.StudsOffsetWorldSpace = Vector3.new(0, 10, 0)
	enseigneCirque.AlwaysOnTop = true
	enseigneCirque.Adornee = sommet
	enseigneCirque.Parent = sommet
	local texteCirque = Instance.new("TextLabel")
	texteCirque.Size = UDim2.new(1, 0, 1, 0)
	texteCirque.BackgroundTransparency = 1
	texteCirque.TextColor3 = Color3.fromRGB(255, 120, 120)
	texteCirque.TextSize = 15
	texteCirque.Font = Enum.Font.GothamBold
	texteCirque.Text = "CIRQUE - " .. district
	texteCirque.Parent = enseigneCirque
	modeleCirque.Parent = ville
	etatMonde.cirque = {quartier = district, expire = os.clock() + 180, modele = modeleCirque}
	notifierTout("Le cirque s'installe dans le quartier " .. district .. " : +25 % de loyer pendant 3 minutes !")
	task.delay(180, function()
		if etatMonde.cirque and etatMonde.cirque.modele == modeleCirque then
			modeleCirque:Destroy()
			etatMonde.cirque = nil
		end
	end)
end

task.spawn(function()
	while true do
		task.wait(600)
		installerCirque()
	end
end)

-- 4) DIVIDENDES DE LA BOURSE : chaque action rapporte 0,4 % de sa base toutes les 2 minutes
task.spawn(function()
	while true do
		task.wait(120)
		for _, joueur in ipairs(Players:GetPlayers()) do
			local d = obtenirDonnees(joueur)
			if d and d.bourse then
				local total = 0
				for i, actionBourse in pairs(d.bourse) do
					local dist = DISTRITS_BOURSE[i]
					local n = tonumber(actionBourse and actionBourse.n) or 0
					if dist and n > 0 then
						total = total + math.floor(n * dist.base * 0.004)
					end
				end
				if total > 0 then
					definirArgent(joueur, d.argent + total)
					notifier(joueur, "Dividendes de la bourse : +" .. formatMontant(total) .. " $ !", true)
				end
			end
		end
	end
end)

-- 5) VOTE DE LA VILLE : les joueurs choisissent un bonus collectif
local function lancerPluieCoffres()
	notifierTout("Des coffres cadeaux apparaissent dans la ville ! Cours les ouvrir !")
	for i = 1, 8 do
		local coffre = Instance.new("Part")
		coffre.Name = "CoffreCadeau"
		coffre.Anchored = true
		coffre.Size = Vector3.new(2.4, 2, 1.6)
		coffre.Color = Color3.fromRGB(255, 200, 60)
		coffre.Material = Enum.Material.Wood
		coffre.CFrame = CFrame.new(math.random(-130, 130), 1.4, math.random(-130, 90)) * CFrame.Angles(0, math.random() * 3, 0)
		coffre.Parent = ville
		local ruban = Instance.new("Part")
		ruban.Anchored = true
		ruban.Size = Vector3.new(0.5, 2.1, 1.7)
		ruban.Color = Color3.fromRGB(230, 60, 90)
		ruban.Material = Enum.Material.Neon
		ruban.CFrame = coffre.CFrame
		ruban.Parent = coffre
		local ouvert = false
		coffre.Touched:Connect(function(toucheur)
			if ouvert then
				return
			end
			local perso = toucheur and toucheur.Parent
			local humain = perso and perso:FindFirstChildOfClass("Humanoid")
			if not humain then
				return
			end
			local joueur = Players:GetPlayerFromCharacter(perso)
			if not joueur then
				return
			end
			ouvert = true
			local gain = math.random(5000, 30000)
			local d = obtenirDonnees(joueur)
			if d then
				definirArgent(joueur, d.argent + gain)
				if gagnerXP then
					gagnerXP(joueur, 10)
				end
				notifier(joueur, "Coffre ouvert : +" .. formatMontant(gain) .. " $ !", true)
			end
			coffre:Destroy()
		end)
		game:GetService("Debris"):AddItem(coffre, 120)
	end
end

local BONUS_VOTE = {
	{nom = "Nuit des loyers x2 (3 min)", lancer = function()
		etatMonde.voteBonus = os.clock() + 180
	end},
	{nom = "Pluie de 8 coffres cadeaux", lancer = function()
		lancerPluieCoffres()
	end},
	{nom = "Averse de meteorites", lancer = function()
		lancerPluieMeteores()
	end},
}

local function demarrerVote()
	if #Players:GetPlayers() == 0 then
		return
	end
	if voteActuel and voteActuel.fin and os.clock() < voteActuel.fin and voteActuel.votes then
		return
	end
	local a = math.random(#BONUS_VOTE)
	local b = a
	while b == a do
		b = math.random(#BONUS_VOTE)
	end
	voteActuel = {options = {BONUS_VOTE[a].nom, BONUS_VOTE[b].nom}, fin = os.clock() + 90, votes = {0, 0}, votants = {}, idxA = a, idxB = b}
	notifierTout("VOTE DE LA VILLE ! Ouvre le panneau de vote (en haut a droite) et choisis ton bonus !")
	task.delay(92, function()
		local voteCourant = voteActuel
		if not voteCourant or not voteCourant.idxA then
			return
		end
		local gagnant = (voteCourant.votes[1] or 0) >= (voteCourant.votes[2] or 0) and 1 or 2
		local modele = BONUS_VOTE[gagnant == 1 and voteCourant.idxA or voteCourant.idxB]
		voteActuel = {resultat = modele.nom, fin = os.clock() + 12}
		notifierTout("Le vote est termine : " .. modele.nom .. " !")
		modele.lancer()
	end)
end

task.spawn(function()
	while true do
		task.wait(480)
		demarrerVote()
	end
end)

-- action "vote" ajoutee au remote Progression
local invokeProgressionV11 = RemoteProgression.OnServerInvoke
RemoteProgression.OnServerInvoke = function(joueur, action, argument)
	if action == "vote" then
		if not voteActuel or not voteActuel.votes then
			return {ok = false, message = "Aucun vote en cours pour l'instant."}
		end
		if os.clock() >= voteActuel.fin then
			return {ok = false, message = "Le vote est deja termine !"}
		end
		local choix = tonumber(argument)
		if choix ~= 1 and choix ~= 2 then
			return {ok = false, message = "Choix invalide."}
		end
		voteActuel.votants = voteActuel.votants or {}
		if voteActuel.votants[joueur.UserId] then
			return {ok = false, message = "Tu as deja vote !"}
		end
		voteActuel.votants[joueur.UserId] = true
		voteActuel.votes[choix] = (voteActuel.votes[choix] or 0) + 1
		return {ok = true, message = "Vote enregistre : " .. voteActuel.options[choix] .. " !"}
	end
	return invokeProgressionV11(joueur, action, argument)
end

-- 6) nouvelles commandes admin : cirque, vote, marche noir
local invokeAdminV11 = RemoteAdmin.OnServerInvoke
RemoteAdmin.OnServerInvoke = function(joueur, action)
	if isAdmin(joueur) then
		local d = obtenirDonnees(joueur)
		if d then
			if action == "cirque" then
				installerCirque()
				return {ok = true, message = "Le cirque arrive dans un quartier !"}
			elseif action == "vote" then
				demarrerVote()
				return {ok = true, message = "Vote de la ville lance !"}
			elseif action == "marchenoir" then
				d.marcheNoir = d.marcheNoir or {}
				d.marcheNoir.aimant = true
				d.marcheNoir.montre = true
				return {ok = true, message = "Aimant a loyers + Montre doree obtenus !"}
			end
		end
	end
	return invokeAdminV11(joueur, action)
end
-- fin v12

-- ============================================================ v13 : reseau electrique, campagnes publicitaires, OVNI et ponton balneaire
-- Note : les types 40 a 43 sont declares dans TYPES_BATIMENTS et decorees dans decorerBatiment.

-- 1) CHAMP D'EOLIENNES : plateau au nord-est avec les 3 centrales (parcelles 79 a 81)
local plateauEnergie = creerPartie(Vector3.new(90, 2, 90), Vector3.new(105, -0.5, -110), Color3.fromRGB(105, 130, 100), Enum.Material.Grass)
plateauEnergie.Name = "PlateauEnergie"
creerPartie(Vector3.new(90, 0.2, 10), Vector3.new(105, 0.2, -70), Color3.fromRGB(70, 70, 75), Enum.Material.Asphalt)
creerParcelleAvancee(79, Vector3.new(120, 0, -130), {typeIndex = 40, socleCouleur = Color3.fromRGB(160, 200, 160)})
creerParcelleAvancee(80, Vector3.new(120, 0, -95), {typeIndex = 41, socleCouleur = Color3.fromRGB(160, 200, 160)})
creerParcelleAvancee(81, Vector3.new(85, 0, -130), {typeIndex = 42, socleCouleur = Color3.fromRGB(160, 200, 160)})

-- 2) PONTON BALNEAIRE : plateforme en bois sur le lac avec le club de plage (parcelles 82 et 83)
local pontonPlage = creerPartie(Vector3.new(100, 1, 24), Vector3.new(-80, 0.5, 140), Color3.fromRGB(190, 155, 100), Enum.Material.WoodPlanks)
pontonPlage.Name = "PontonPlage"
-- decor du ponton : palmiers en pot, parasols et plongeoir
for i, posPlage in ipairs({Vector3.new(-125, 1, 132), Vector3.new(-95, 1, 148), Vector3.new(-65, 1, 132), Vector3.new(-35, 1, 148)}) do
	creerPartie(Vector3.new(1, 7, 1), posPlage + Vector3.new(0, 3.5, 0), Color3.fromRGB(140, 100, 60), Enum.Material.Wood)
	creerPartie(Vector3.new(5, 0.8, 5), posPlage + Vector3.new(0, 7.4, 0), Color3.fromRGB(90, 180, 80), Enum.Material.Grass)
end
for i, posParasol in ipairs({Vector3.new(-120, 1, 140), Vector3.new(-80, 1, 146), Vector3.new(-40, 1, 134)}) do
	creerPartie(Vector3.new(0.3, 4, 0.3), posParasol + Vector3.new(0, 2, 0), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic)
	creerPartie(Vector3.new(5, 0.4, 5), posParasol + Vector3.new(0, 4.2, 0), i == 2 and Color3.fromRGB(240, 90, 90) or Color3.fromRGB(250, 220, 90), Enum.Material.Fabric)
end
local plongeoir = creerPartie(Vector3.new(1, 0.4, 6), Vector3.new(-135, 4, 140), Color3.fromRGB(240, 240, 250), Enum.Material.SmoothPlastic)
creerPartie(Vector3.new(1, 4, 1), Vector3.new(-138, 2, 143), Color3.fromRGB(220, 220, 230), Enum.Material.Metal)
creerParcelleAvancee(82, Vector3.new(-110, 1, 140), {typeIndex = 43, socleCouleur = Color3.fromRGB(240, 215, 150)})
creerParcelleAvancee(83, Vector3.new(-50, 1, 140), {typeIndex = 19, socleCouleur = Color3.fromRGB(240, 215, 150)})

-- panneau d'acces au ponton
creerTeleporteur(Vector3.new(-115, 0.4, 124), Vector3.new(-110, 3, 138), "Aller au ponton balneaire", Color3.fromRGB(120, 220, 250))
creerTeleporteur(Vector3.new(-110, 1.4, 132), Vector3.new(-110, 3, 118), "Retour en ville", Color3.fromRGB(120, 220, 250))

-- 3) CAMPAGNES PUBLICITAIRES : +20 % de loyers pendant 3 minutes pour 50 000 $
local PRIX_PUB = 50000
local invokeProgressionV12 = RemoteProgression.OnServerInvoke
RemoteProgression.OnServerInvoke = function(joueur, action, argument)
	if action == "pub" then
		local d = obtenirDonnees(joueur)
		if not d then
			return {ok = false, message = "Erreur, reessaie dans un instant."}
		end
		if d.pubFin and os.clock() < d.pubFin then
			return {ok = false, message = "Ta campagne publicitaire est deja en cours !"}
		end
		if (d.argent or 0) < PRIX_PUB then
			return {ok = false, message = "Il te manque " .. formatMontant(PRIX_PUB - d.argent) .. " $ pour la campagne !"}
		end
		definirArgent(joueur, d.argent - PRIX_PUB)
		d.pubFin = os.clock() + 180
		if enregistrerJournal then
			enregistrerJournal(joueur, "Campagne publicitaire achetee (+20 %, 3 min)")
		end
		return {ok = true, message = "Campagne lancee : +20 % de loyers pendant 3 minutes !"}
	end
	return invokeProgressionV12(joueur, action, argument)
end

-- 4) INVASION D'OVNI : un disque volant traverse la ville et lache des gemmes extraterrestres
local TweenServiceOvni = game:GetService("TweenService")
local function lancerInvasionOvni()
	if #Players:GetPlayers() == 0 then
		return
	end
	notifierTout("Un OVNI survole la ville ! Ses gemmes extraterrestres tombent partout, cours les attraper !")
	local ovni = Instance.new("Part")
	ovni.Name = "Ovni"
	ovni.Anchored = true
	ovni.CanCollide = false
	ovni.Shape = Enum.PartType.Cylinder
	ovni.Size = Vector3.new(3, 14, 14)
	ovni.Color = Color3.fromRGB(160, 170, 190)
	ovni.Material = Enum.Material.Metal
	ovni.CFrame = CFrame.new(-170, 60, -20) * CFrame.Angles(0, 0, math.rad(90))
	ovni.Parent = ville
	local domeOvni = Instance.new("Part")
	domeOvni.Anchored = true
	domeOvni.CanCollide = false
	domeOvni.Shape = Enum.PartType.Ball
	domeOvni.Size = Vector3.new(7, 7, 7)
	domeOvni.Color = Color3.fromRGB(120, 255, 180)
	domeOvni.Material = Enum.Material.Neon
	domeOvni.Transparency = 0.3
	domeOvni.CFrame = CFrame.new(-170, 64, -20)
	domeOvni.Parent = ville
	local lumiereOvni = Instance.new("PointLight")
	lumiereOvni.Color = Color3.fromRGB(120, 255, 180)
	lumiereOvni.Range = 30
	lumiereOvni.Brightness = 4
	lumiereOvni.Parent = domeOvni
	local tweenOvni = TweenServiceOvni:Create(ovni, TweenInfo.new(30, Enum.EasingStyle.Linear), {CFrame = CFrame.new(320, 60, -20) * CFrame.Angles(0, 0, math.rad(90))})
	TweenServiceOvni:Create(domeOvni, TweenInfo.new(30, Enum.EasingStyle.Linear), {CFrame = CFrame.new(320, 64, -20)}):Play()
	tweenOvni:Play()
	game:GetService("Debris"):AddItem(ovni, 32)
	game:GetService("Debris"):AddItem(domeOvni, 32)
	for i = 1, 5 do
		task.delay(4 + i * 4, function()
			local gemme = Instance.new("Part")
			gemme.Name = "GemmeAlien"
			gemme.Anchored = true
			gemme.CanCollide = false
			gemme.Size = Vector3.new(2, 3.2, 2)
			gemme.Color = Color3.fromRGB(120, 255, 180)
			gemme.Material = Enum.Material.Neon
			gemme.CFrame = CFrame.new(math.random(-130, 130), 1.8, math.random(-130, 90)) * CFrame.Angles(0, math.random() * 3, 0)
			gemme.Parent = ville
			local valeurGemme = math.random(5000, 15000)
			local prise = false
			gemme.Touched:Connect(function(toucheur)
				if prise then
					return
				end
				local perso = toucheur and toucheur.Parent
				local humain = perso and perso:FindFirstChildOfClass("Humanoid")
				if not humain then
					return
				end
				local joueur = Players:GetPlayerFromCharacter(perso)
				if not joueur then
					return
				end
				prise = true
				local d = obtenirDonnees(joueur)
				if d then
					definirArgent(joueur, d.argent + valeurGemme)
					if gagnerXP then
						gagnerXP(joueur, 30)
					end
					notifier(joueur, "Gemme extraterrestre : +" .. formatMontant(valeurGemme) .. " $ (+30 XP) !", true)
				end
				gemme:Destroy()
			end)
			game:GetService("Debris"):AddItem(gemme, 60)
		end)
	end
end

task.spawn(function()
	while true do
		task.wait(420)
		lancerInvasionOvni()
	end
end)

-- 5) nouvelles commandes admin : energie, pub, ovni
local invokeAdminV12 = RemoteAdmin.OnServerInvoke
RemoteAdmin.OnServerInvoke = function(joueur, action)
	if isAdmin(joueur) then
		local d = obtenirDonnees(joueur)
		if d then
			if action == "energie" then
				local libres = {}
				for _, donnees in ipairs(parcelles) do
					if donnees.typeIndex and donnees.typeIndex >= 40 and donnees.typeIndex <= 42
						and donnees.etat == "libre" then
						table.insert(libres, donnees)
					end
				end
				if #libres == 0 then
					return {ok = false, message = "Toutes les centrales sont deja construites !"}
				end
				local remboursement = 0
				for _, donnees in ipairs(libres) do
					local t = TYPES_BATIMENTS[donnees.typeIndex]
					remboursement = remboursement + (t and t.prix or 0)
				end
				definirArgent(joueur, d.argent + remboursement)
				for _, donnees in ipairs(libres) do
					if acheter then
						acheter(joueur, donnees)
					end
				end
				return {ok = true, message = #libres .. " centrale(s) achetee(s) gratuitement !"}
			elseif action == "pub" then
				d.pubFin = os.clock() + 300
				return {ok = true, message = "Campagne publicitaire gratuite de 5 minutes !"}
			elseif action == "ovni" then
				lancerInvasionOvni()
				return {ok = true, message = "Invasion d'OVNI lancee !"}
			end
		end
	end
	return invokeAdminV12(joueur, action)
end
-- fin v13

-- ============================================================ v13.1 : quartiers tres distinctifs + fleches de tutoriel

-- 1) GRANDS SOLS COLORS par quartier (les 4 rangées de la ville de base)
local COULEURS_QUARTIERS = {
	["Populaire"] = {couleur = Color3.fromRGB(125, 175, 110), nom = "QUARTIER POPULAIRE"},
	["Affaires"] = {couleur = Color3.fromRGB(115, 160, 215), nom = "QUARTIER DES AFFAIRES"},
	["Premium"] = {couleur = Color3.fromRGB(225, 190, 100), nom = "QUARTIER PREMIUM"},
	["Gratte-ciel"] = {couleur = Color3.fromRGB(165, 125, 215), nom = "QUARTIER GRATTE-CIEL"},
	Culturel = {couleur = Color3.fromRGB(190, 150, 220), nom = "QUARTIER CULTUREL"},
	Commerce = {couleur = Color3.fromRGB(120, 200, 140), nom = "QUARTIER DU COMMERCE"},
	Village = {couleur = Color3.fromRGB(240, 200, 120), nom = "VILLAGE"},
	Loisirs = {couleur = Color3.fromRGB(140, 200, 120), nom = "QUARTIER DES LOISIRS"},
	Industriel = {couleur = Color3.fromRGB(150, 140, 130), nom = "QUARTIER INDUSTRIEL"},
	Aeroport = {couleur = Color3.fromRGB(170, 170, 180), nom = "QUARTIER DE L'AEROPORT"},
}
-- plaques de sol geantes pour les 4 rangées (les routes passent au-dessus)
local RANGES_BASE = {
	{z = -81, nom = "Populaire"},
	{z = -27, nom = "Affaires"},
	{z = 27, nom = "Premium"},
	{z = 81, nom = "Gratte-ciel"},
}
for _, rangee in ipairs(RANGES_BASE) do
	local info = COULEURS_QUARTIERS[rangee.nom]
	local plaque = creerPartie(Vector3.new(276, 0.15, 54), Vector3.new(0, 0.07, rangee.z), info.couleur, Enum.Material.Grass)
	plaque.Name = "SolQuartier_" .. rangee.nom
end

-- 2) ARCHES D'ENTREE au-dessus des grandes routes
local function creerArcheQuartier(position, texte, couleur, leLongDeX)
	local ecart = Vector3.new(0, 0, 9)
	if leLongDeX then
		ecart = Vector3.new(9, 0, 0)
	end
	for i = -1, 1, 2 do
		local pilier = creerPartie(Vector3.new(2, 12, 2), position + ecart * i + Vector3.new(0, 6, 0), couleur, Enum.Material.SmoothPlastic)
		pilier.Name = "PilierArche"
	end
	local poutre = creerPartie(Vector3.new(2, 2, 20), position + Vector3.new(0, 13, 0), couleur, Enum.Material.Neon)
	if leLongDeX then
		poutre.Size = Vector3.new(20, 2, 2)
	end
	poutre.Name = "PoutreArche"
	local affiche = Instance.new("BillboardGui")
	affiche.Size = UDim2.new(0, 220, 0, 40)
	affiche.StudsOffsetWorldSpace = Vector3.new(0, 3.5, 0)
	affiche.AlwaysOnTop = false
	affiche.MaxDistance = 180
	affiche.Adornee = poutre
	affiche.Parent = poutre
	local texteAffiche = Instance.new("TextLabel")
	texteAffiche.Size = UDim2.new(1, 0, 1, 0)
	texteAffiche.BackgroundTransparency = 1
	texteAffiche.TextColor3 = Color3.fromRGB(255, 255, 255)
	texteAffiche.TextSize = 17
	texteAffiche.Font = Enum.Font.GothamBold
	texteAffiche.TextStrokeTransparency = 0.4
	texteAffiche.Text = texte
	texteAffiche.Parent = affiche
end

-- arches de la ville de base (au nord de chaque grande route horizontale)
creerArcheQuartier(Vector3.new(0, 0, -54), "NORD : " .. COULEURS_QUARTIERS["Populaire"].nom, COULEURS_QUARTIERS["Populaire"].couleur, false)
creerArcheQuartier(Vector3.new(0, 0, 0), "NORD : " .. COULEURS_QUARTIERS["Affaires"].nom, COULEURS_QUARTIERS["Affaires"].couleur, false)
creerArcheQuartier(Vector3.new(0, 0, 54), "NORD : " .. COULEURS_QUARTIERS["Premium"].nom, COULEURS_QUARTIERS["Premium"].couleur, false)
-- arches des quartiers externes (sur leurs routes d'acces)
creerArcheQuartier(Vector3.new(145, 0, -200), COULEURS_QUARTIERS.Industriel.nom, COULEURS_QUARTIERS.Industriel.couleur, false)
creerArcheQuartier(Vector3.new(180, 0, 152), COULEURS_QUARTIERS.Aeroport.nom, COULEURS_QUARTIERS.Aeroport.couleur, false)
creerArcheQuartier(Vector3.new(105, 0, -70), "CHAMP D'ENERGIE", Color3.fromRGB(120, 220, 130), false)
creerArcheQuartier(Vector3.new(330, 0, 50), "CENTRE D'AFFAIRES", Color3.fromRGB(120, 180, 255), false)

-- 3) DRAPEAUX GEANTS aux coins de la ville de base (2 par rangée)
for _, rangee in ipairs(RANGES_BASE) do
	local info = COULEURS_QUARTIERS[rangee.nom]
	for _, x in ipairs({-131, 131}) do
		local mat = creerPartie(Vector3.new(0.5, 20, 0.5), Vector3.new(x, 10, rangee.z), Color3.fromRGB(200, 200, 210), Enum.Material.Metal)
		mat.Name = "MatsDrapeau"
		local drapeau = creerPartie(Vector3.new(0.3, 5, 8), Vector3.new(x + (x > 0 and -4.2 or 4.2), 16.5, rangee.z), info.couleur, Enum.Material.SmoothPlastic)
		drapeau.Name = "DrapeauQuartier"
		local etiquete = Instance.new("BillboardGui")
		etiquete.Size = UDim2.new(0, 200, 0, 34)
		etiquete.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
		etiquete.AlwaysOnTop = false
		etiquete.MaxDistance = 200
		etiquete.Adornee = mat
		etiquete.Parent = mat
		local texteEtiquete = Instance.new("TextLabel")
		texteEtiquete.Size = UDim2.new(1, 0, 1, 0)
		texteEtiquete.BackgroundTransparency = 1
		texteEtiquete.TextColor3 = info.couleur
		texteEtiquete.TextSize = 14
		texteEtiquete.Font = Enum.Font.GothamBold
		texteEtiquete.TextStrokeTransparency = 0.5
		texteEtiquete.Text = info.nom
		texteEtiquete.Parent = etiquete
	end
end

-- 4) FLECHES 3D DE TUTORIEL : un faisceau lumineux + une fleche au-dessus de la cible
local flechesTutoriel = {}

local function supprimerFlecheTutoriel(userId)
	local modele = flechesTutoriel[userId]
	if modele then
		modele:Destroy()
		flechesTutoriel[userId] = nil
	end
end

local function cibleTutoriel(joueur, d)
	if (d.tutoriel.etape or 0) == 0 then
		-- etape 1 : la premiere parcelle libre de la ville de base
		for _, donnees in ipairs(parcelles) do
			if donnees.index and donnees.index <= 24 and donnees.etat == "libre" then
				return donnees.position
			end
		end
	else
		-- etapes 2 et 3 : le batiment du joueur
		for _, donnees in ipairs(parcelles) do
			if donnees.index and donnees.index <= 24 and donnees.etat == "possede" and donnees.proprietaire == joueur then
				return donnees.position
			end
		end
	end
	return nil
end

task.spawn(function()
	while true do
		task.wait(0.8)
		local bob = math.sin(os.clock() * 3) * 0.8
		for _, joueur in ipairs(Players:GetPlayers()) do
			local d = obtenirDonnees(joueur)
			local cible = nil
			if d and d.tutoriel and not d.tutoriel.fait then
				cible = cibleTutoriel(joueur, d)
			end
			local modele = flechesTutoriel[joueur.UserId]
			if not cible then
				if modele then
					supprimerFlecheTutoriel(joueur.UserId)
				end
			else
				if not modele or not modele.Parent then
					supprimerFlecheTutoriel(joueur.UserId)
					modele = Instance.new("Model")
					modele.Name = "FlecheTutoriel_" .. joueur.UserId
					local faisceau = Instance.new("Part")
					faisceau.Name = "Faisceau"
					faisceau.Anchored = true
					faisceau.CanCollide = false
					faisceau.Shape = Enum.PartType.Cylinder
					faisceau.Size = Vector3.new(26, 2.2, 2.2)
					faisceau.Color = Color3.fromRGB(255, 220, 60)
					faisceau.Material = Enum.Material.Neon
					faisceau.Transparency = 0.55
					faisceau.CFrame = CFrame.new(cible + Vector3.new(0, 37, 0)) * CFrame.Angles(0, 0, math.rad(90))
					faisceau.Parent = modele
					local hampe = Instance.new("Part")
					hampe.Name = "Hampe"
					hampe.Anchored = true
					hampe.CanCollide = false
					hampe.Size = Vector3.new(1, 6, 1)
					hampe.Color = Color3.fromRGB(255, 220, 60)
					hampe.Material = Enum.Material.Neon
					hampe.Parent = modele
					local brancheG = Instance.new("Part")
					brancheG.Name = "BrancheG"
					brancheG.Anchored = true
					brancheG.CanCollide = false
					brancheG.Size = Vector3.new(0.9, 4.2, 0.9)
					brancheG.Color = Color3.fromRGB(255, 220, 60)
					brancheG.Material = Enum.Material.Neon
					brancheG.Parent = modele
					local brancheD = brancheG:Clone()
					brancheD.Name = "BrancheD"
					brancheD.Parent = modele
					local etiquette = Instance.new("BillboardGui")
					etiquette.Size = UDim2.new(0, 190, 0, 34)
					etiquette.StudsOffsetWorldSpace = Vector3.new(0, 6, 0)
					etiquette.AlwaysOnTop = true
					etiquette.Parent = hampe
					local texteEtiquette = Instance.new("TextLabel")
					texteEtiquette.Size = UDim2.new(1, 0, 1, 0)
					texteEtiquette.BackgroundTransparency = 1
					texteEtiquette.TextColor3 = Color3.fromRGB(255, 230, 110)
					texteEtiquette.TextSize = 15
					texteEtiquette.Font = Enum.Font.GothamBold
					texteEtiquette.TextStrokeTransparency = 0.3
					texteEtiquette.Text = "SUIS LA FLECHE !"
					texteEtiquette.Parent = etiquette
					modele.Parent = ville
					flechesTutoriel[joueur.UserId] = modele
				end
				-- positionne la fleche au-dessus de la cible (pointe vers le bas)
				local sommet = cible + Vector3.new(0, 20 + bob, 0)
				local hampe = modele:FindFirstChild("Hampe")
				if hampe then
					hampe.CFrame = CFrame.new(sommet + Vector3.new(0, 2.5, 0))
				end
				local brancheG = modele:FindFirstChild("BrancheG")
				if brancheG then
					brancheG.CFrame = CFrame.new(sommet + Vector3.new(-1.1, -0.9, 0)) * CFrame.Angles(0, 0, math.rad(-45))
				end
				local brancheD = modele:FindFirstChild("BrancheD")
				if brancheD then
					brancheD.CFrame = CFrame.new(sommet + Vector3.new(1.1, -0.9, 0)) * CFrame.Angles(0, 0, math.rad(45))
				end
				local faisceau = modele:FindFirstChild("Faisceau")
				if faisceau then
					faisceau.CFrame = CFrame.new(cible + Vector3.new(0, 37, 0)) * CFrame.Angles(0, 0, math.rad(90))
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(joueur)
	supprimerFlecheTutoriel(joueur.UserId)
end)
-- fin v13.1
