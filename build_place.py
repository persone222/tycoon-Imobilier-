#!/usr/bin/env python3
"""Genere TycoonInvestisseur.rbxlx, une place Roblox prete a ouvrir dans Studio."""

import os
from xml.sax.saxutils import escape

RACINE = os.path.dirname(os.path.abspath(__file__))
COMPTEUR = {"n": 0}


def referent():
    COMPTEUR["n"] += 1
    return f"RBX{COMPTEUR['n']}"


def cdata(texte):
    assert "]]>" not in texte, "sequence ]]> interdite dans les sources"
    return f"<![CDATA[{texte}]]>"


def item(classe, proprietes="", enfants=""):
    props = f"\n      {proprietes}" if proprietes else ""
    return (
        f'    <Item class="{classe}" referent="{referent()}">\n'
        f"      <Properties>\n"
        f'        <string name="Name">{escape(nom_local)}</string>\n'
        f"{props}\n"
        f"      </Properties>\n"
        f"{enfants}"
        f"    </Item>\n"
    )


nom_local = ""
_contenu_script = {}


def instance(classe, nom, proprietes="", enfants=""):
    global nom_local
    nom_local = nom
    return item(classe, proprietes, enfants)


def script(classe, nom, chemin_source):
    global nom_local
    nom_local = nom
    with open(os.path.join(RACINE, chemin_source), "r", encoding="utf-8") as f:
        source = f.read()
    props = f"        <bool name=\"Disabled\">false</bool>\n        <ProtectedString name=\"Source\">{cdata(source)}</ProtectedString>"
    return (
        f'    <Item class="{classe}" referent="{referent()}">\n'
        f"      <Properties>\n"
        f'        <string name="Name">{escape(nom)}</string>\n'
        f"{props}\n"
        f"      </Properties>\n"
        f"    </Item>\n"
    )


def cframe(x, y, z):
    return (
        "<CoordinateFrame name=\"CFrame\">\n"
        f"          <X>{x}</X><Y>{y}</Y><Z>{z}</Z>\n"
        "          <R00>1</R00><R01>0</R01><R02>0</R02>\n"
        "          <R10>0</R10><R11>1</R11><R12>0</R12>\n"
        "          <R20>0</R20><R21>0</R21><R22>1</R22>\n"
        "        </CoordinateFrame>"
    )


def vector3(nom, x, y, z):
    return (
        f"<Vector3 name=\"{nom}\">\n"
        f"          <X>{x}</X><Y>{y}</Y><Z>{z}</Z>\n"
        "        </Vector3>"
    )


def construire():
    spawn = instance(
        "SpawnLocation",
        "Apparition",
        proprietes=(
            f"        {vector3('size', 12, 1, 12)}\n"
            f"        {cframe(0, 0.5, 125)}\n"
            "        <bool name=\"Anchored\">true</bool>\n"
            "        <bool name=\"Neutral\">true</bool>\n"
            "        <float name=\"Duration\">0</float>"
        ),
    )

    workspace = (
        '    <Item class="Workspace" referent="RBXWS">\n'
        "      <Properties>\n"
        '        <string name="Name">Workspace</string>\n'
        "      </Properties>\n"
        f"{spawn}"
        "    </Item>\n"
    )

    remotes = (
        instance("RemoteEvent", "Notification")
        + instance("RemoteEvent", "MAJArgent")
        + instance("RemoteFunction", "VerifierCode")
        + instance("RemoteFunction", "Reincarner")
        + instance("RemoteEvent", "CollecterTout")
        + instance("RemoteFunction", "Classement")
        + instance("RemoteFunction", "Banque")
        + instance("RemoteFunction", "Fiscalite")
        + instance("RemoteFunction", "Enchere")
        + instance("RemoteEvent", "InfoMonde")
        + instance("RemoteFunction", "Progression")
        + instance("RemoteFunction", "Personnaliser")
        + instance("RemoteEvent", "Effet")
        + instance("RemoteFunction", "Construire")
        + instance("RemoteFunction", "Bourse")
        + instance("RemoteFunction", "Admin")
    )
    dossier_remotes = instance("Folder", "TycoonRemotes", enfants=remotes)

    replicated = (
        '    <Item class="ReplicatedStorage" referent="RBXRS">\n'
        "      <Properties>\n"
        '        <string name="Name">ReplicatedStorage</string>\n'
        "      </Properties>\n"
        f"{dossier_remotes}"
        "    </Item>\n"
    )

    script_serveur = script("Script", "TycoonServeur", "src/TycoonServeur.server.lua")
    sss = (
        '    <Item class="ServerScriptService" referent="RBXSSS">\n'
        "      <Properties>\n"
        '        <string name="Name">ServerScriptService</string>\n'
        "      </Properties>\n"
        f"{script_serveur}"
        "    </Item>\n"
    )

    script_client = script("LocalScript", "TycoonInterface", "src/TycoonInterface.client.lua")
    starter_scripts = (
        '      <Item class="StarterPlayerScripts" referent="RBXSPS">\n'
        "        <Properties>\n"
        '          <string name="Name">StarterPlayerScripts</string>\n'
        "        </Properties>\n"
        f"        {script_client.strip()}\n"
        "      </Item>\n"
    )
    starter_player = (
        '    <Item class="StarterPlayer" referent="RBXSP">\n'
        "      <Properties>\n"
        '        <string name="Name">StarterPlayer</string>\n'
        "      </Properties>\n"
        f"{starter_scripts}"
        "    </Item>\n"
    )

    lighting = (
        '    <Item class="Lighting" referent="RBXL">\n'
        "      <Properties>\n"
        '        <string name="Name">Lighting</string>\n'
        "        <float name=\"Brightness\">2.5</float>\n"
        "        <float name=\"ClockTime\">14</float>\n"
        "      </Properties>\n"
        "    </Item>\n"
    )

    return (
        '<roblox xmlns:xmime="http://schemas.microsoft.com/appx/2010/manifest" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n'
        f"{workspace}{replicated}{sss}{starter_player}{lighting}"
        "</roblox>\n"
    )


def principal():
    contenu = construire()
    sortie = os.path.join(RACINE, "TycoonInvestisseur.rbxlx")
    with open(sortie, "w", encoding="utf-8") as f:
        f.write(contenu)
    print(f"OK : {sortie} ({os.path.getsize(sortie)} octets)")


if __name__ == "__main__":
    principal()
