"""Deixa os .import das texturas da mata no modo certo (VRAM em alta qualidade, com mipmaps) antes do --import do Godot."""
import os, glob
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'texturas')
for f in glob.glob(D + '/mata_*'):
    if f.endswith('.import'): continue
    n = os.path.basename(f); splat = 'splat' in n or 'ruido' in n
    if os.path.exists(f + '.import') and 'compress/mode=%d' % (0 if splat else 2) in open(f + '.import').read(): continue
    open(f + '.import', 'w').write(f'''[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/texturas/{n}"\n\n[params]\n\ncompress/mode={0 if splat else 2}\ncompress/high_quality={'false' if splat else 'true'}\ncompress/lossy_quality=0.7\ncompress/hdr_compression=1\ncompress/normal_map=2\ncompress/channel_pack=0\nmipmaps/generate=true\nmipmaps/limit=-1\nroughness/mode=1\nroughness/src_normal=""\nprocess/fix_alpha_border=false\nprocess/premult_alpha=false\nprocess/normal_map_invert_y=false\nprocess/hdr_as_srgb=false\nprocess/hdr_clamp_exposure=false\nprocess/size_limit=0\ndetect_3d/compress_to=0\n''')
