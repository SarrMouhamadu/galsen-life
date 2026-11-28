#!/usr/bin/env python3
"""
Galsen Life V2 — Script d'import automatique pour Unreal Engine 5 Editor.

Exécution dans UE5 Editor :
  Outils -> Exécuter un script Python -> GalsenLifeV2_UE5/Scripts/import_galsen_assets.py
Ou en ligne de commande :
  UnrealEditor-Cmd GalsenLifeV2.uproject -ExecutePythonScript=Scripts/import_galsen_assets.py

Ce script importe automatiquement depuis le dépôt Galsen Life :
  1. Les données GIS de Dakar (dakar_plateau.geojson) -> Content/Data/
  2. Les 4 HDRI 2K CC0 (.exr) -> /Game/Environments/HDRI/
  3. Les 3 matériaux PBR 2K CC0 (Concrete049, Asphalt033, Road012A) avec câblage auto
     BaseColor / NormalDX / Roughness / AmbientOcclusion -> /Game/Materials/PBR/
  4. Les 15 véhicules 3D (.glb : Car Rapide, Taxi, Ndiaga, Clando, Police, SUV, BRT...)
     -> /Game/Vehicles/Meshes/
"""

import glob
import os
import shutil

try:
    import unreal
except ImportError:
    unreal = None


SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
UE_PROJECT_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
REPO_ROOT = os.path.abspath(os.path.join(UE_PROJECT_DIR, ".."))
PACK_DIR = os.path.join(REPO_ROOT, "GALSEN_LIFE_V2_REUSABLE_PACK")


def copy_geojson_data() -> str:
    src = os.path.join(
        PACK_DIR,
        "03_GEOGRAPHIC_SENEGAL_DAKAR",
        "dakar_osm_geojson",
        "dakar_plateau.geojson",
    )
    dst_dir = os.path.join(UE_PROJECT_DIR, "Content", "Data")
    os.makedirs(dst_dir, exist_ok=True)
    dst = os.path.join(dst_dir, "dakar_plateau.geojson")
    if os.path.isfile(src):
        shutil.copy2(src, dst)
        print(f"[GALSEN UE5] GeoJSON copie -> {dst}")
    else:
        print(f"[GALSEN UE5][WARN] GeoJSON introuvable : {src}")
    return dst


def _build_import_task(filename: str, dest_path: str):
    task = unreal.AssetImportTask()
    task.filename = filename
    task.destination_path = dest_path
    task.automated = True
    task.save = True
    task.replace_existing = True
    return task


def import_hdris() -> None:
    hdri_root = os.path.join(PACK_DIR, "01_HDRI_ENVIRONMENTS_CC0")
    exr_files = sorted(glob.glob(os.path.join(hdri_root, "**", "*.exr"), recursive=True))
    tasks = [_build_import_task(f, "/Game/Environments/HDRI") for f in exr_files]
    if tasks:
        unreal.AssetToolsHelpers.get_asset_tools().import_asset_tasks(tasks)
        print(f"[GALSEN UE5] {len(tasks)} HDRI 2K importes dans /Game/Environments/HDRI")


def import_pbr_materials() -> None:
    pbr_root = os.path.join(PACK_DIR, "02_PBR_MATERIALS_CC0")
    asset_tools = unreal.AssetToolsHelpers.get_asset_tools()
    mat_lib = unreal.MaterialEditingLibrary

    for folder in sorted(os.listdir(pbr_root)):
        full = os.path.join(pbr_root, folder)
        if not os.path.isdir(full):
            continue
        mat_name = folder.split("_", 1)[-1]  # ex: 14_Asphalt033 -> Asphalt033
        dest_dir = f"/Game/Materials/PBR/{mat_name}"

        # Importer uniquement les maps utiles UE5 (Color, NormalDX, Roughness, AmbientOcclusion)
        wanted_suffixes = ("_Color.jpg", "_NormalDX.jpg", "_Roughness.jpg", "_AmbientOcclusion.jpg")
        tex_files = [
            os.path.join(full, fn)
            for fn in sorted(os.listdir(full))
            if fn.endswith(wanted_suffixes)
        ]
        if not tex_files:
            continue

        tasks = [_build_import_task(tf, dest_dir) for tf in tex_files]
        asset_tools.import_asset_tasks(tasks)

        # Creer le Material UE5 et cabler les textures
        mat_asset_name = f"M_{mat_name}"
        mat_path = f"{dest_dir}/{mat_asset_name}"
        if unreal.EditorAssetLibrary.does_asset_exist(mat_path):
            mat = unreal.EditorAssetLibrary.load_asset(mat_path)
        else:
            mat = asset_tools.create_asset(mat_asset_name, dest_dir, unreal.Material, unreal.MaterialFactoryNew())

        mapping = [
            ("_Color", unreal.MaterialProperty.MP_BASE_COLOR, False, -400, -300),
            ("_Roughness", unreal.MaterialProperty.MP_ROUGHNESS, True, -400, -50),
            ("_AmbientOcclusion", unreal.MaterialProperty.MP_AMBIENT_OCCLUSION, True, -400, 200),
            ("_NormalDX", unreal.MaterialProperty.MP_NORMAL, True, -400, 450),
        ]
        for suffix, prop, linear, px, py in mapping:
            matches = [
                a for a in unreal.EditorAssetLibrary.list_assets(dest_dir, recursive=False)
                if suffix in a
            ]
            if not matches:
                continue
            tex = unreal.EditorAssetLibrary.load_asset(matches[0])
            if isinstance(tex, unreal.Texture2D):
                # Full iOS (Metal + ASTC) : textures PBR 2K nettes supportées nativement
                tex.max_texture_size = 2048
                if suffix == "_NormalDX":
                    tex.compression_settings = unreal.TextureCompressionSettings.TC_NORMALMAP
                    tex.srgb = False
                elif linear:
                    tex.srgb = False
                tex.post_edit_change()
                node = mat_lib.create_material_expression(mat, unreal.MaterialExpressionTextureSample, px, py)
                node.texture = tex
                if suffix == "_NormalDX":
                    node.sampler_type = unreal.MaterialSamplerType.SAMPLERTYPE_NORMAL
                elif linear:
                    node.sampler_type = unreal.MaterialSamplerType.SAMPLERTYPE_LINEAR_COLOR
                mat_lib.connect_material_property(node, "RGB", prop)

        mat_lib.recompile_material(mat)
        unreal.EditorAssetLibrary.save_asset(mat_path)
        print(f"[GALSEN UE5] Materiau PBR cable : {mat_path}")


def import_vehicles_glb() -> None:
    veh_dir = os.path.join(REPO_ROOT, "vehicles")
    glb_files = sorted(glob.glob(os.path.join(veh_dir, "*.glb")))
    tasks = [_build_import_task(f, "/Game/Vehicles/Meshes") for f in glb_files]
    if tasks:
        unreal.AssetToolsHelpers.get_asset_tools().import_asset_tasks(tasks)
        print(f"[GALSEN UE5] {len(tasks)} vehicules GLB importes dans /Game/Vehicles/Meshes")


def main() -> None:
    copy_geojson_data()
    if unreal is None:
        print("[GALSEN UE5] Lance ce script depuis Unreal Engine 5 Editor (module 'unreal' requis pour l'import d'assets).")
        return
    import_hdris()
    import_pbr_materials()
    import_vehicles_glb()
    unreal.EditorAssetLibrary.save_directory("/Game", only_if_is_dirty=True, recursive=True)
    print("[GALSEN UE5] Import complet termine avec succes !")


if __name__ == "__main__":
    main()
