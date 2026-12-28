"""Importa SOMENTE para uso dentro do jogo. Não publique som/licenciado/.
Uso: python importar_sons.py ZombieHorrorPackageFree.zip zombie_apocalypse_sfx_96_2026-12.zip
Requer ffmpeg. Converte para mono para posicionamento espacial e preserva dinâmica.
"""
import pathlib, subprocess, sys, tempfile, zipfile
ROOT = pathlib.Path(__file__).resolve().parent
OUT = ROOT / "som" / "licenciado"
OUT.mkdir(parents=True, exist_ok=True)
C = {}
for arg in sys.argv[1:]:
    with zipfile.ZipFile(arg) as z:
        for n in z.namelist():
            if "/OGG/" in n and n.endswith(".ogg") and not n.startswith("__MACOSX"):
                C[pathlib.PurePosixPath(n).stem] = z.read(n)
mapa = {
    "tiro": ["pistol_shot"], "seco": ["dry_fire"], "tira": ["pistol_reload"],
    "dor": ["survivor_hurt_m"], "morte_heroi": ["survivor_death_m"],
    "soco": ["Impact_Flesh_001", "Impact_Flesh_002", "Impact_Flesh_003"],
    "acerta": ["Impact_Flesh_001", "Impact_Flesh_002"],
    "cabeca": ["Impact_Flesh_003"],
    "corpo": ["Foley_BodyFall_001","Foley_BodyFall_002","Foley_BodyFall_003"],
    "mordida": ["Zombie_Attack_Bite_001","Zombie_Attack_Bite_002"],
    "golpe": ["Foley_Movement_Clothes_A_001","Foley_Movement_Clothes_A_002"],
}
for tipo, voz in enumerate(("001", "003")):
    for evento, fonte in (("geme","Idle"),("ataca","Attack"),("ferido","Hurt")):
        mapa[f"{evento}{tipo}"] = [f"Zombie{voz}_{fonte}_A_{i:03}" for i in range(1,4)]
with tempfile.TemporaryDirectory() as tmp:
    src = pathlib.Path(tmp) / "orig.ogg"
    for nome, clips in mapa.items():
        for i, clip in enumerate(clips):
            if clip not in C: raise SystemExit(f"Arquivo não encontrado: {clip}")
            src.write_bytes(C[clip])
            # Tecido breve acompanha a ação; mordida isolada não se prolonga
            # depois de o personagem se desvencilhar.
            filtro = {"golpe":"atrim=duration=0.32,afade=t=out:st=0.24:d=0.08","mordida":"atrim=duration=0.72,afade=t=out:st=0.57:d=0.15"}.get(nome, "anull")
            subprocess.run(["ffmpeg","-v","error","-y","-i",str(src),"-af",filtro,"-ac","1","-ar","44100","-c:a","libvorbis","-q:a","5",str(OUT/f"{nome}_{i}.ogg")],check=True)
print("Importados",len(list(OUT.glob("*.ogg"))),"sons licenciados para o jogo.")
