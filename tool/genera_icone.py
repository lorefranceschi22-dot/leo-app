"""Ricava il simbolo del logo LEO e genera le anteprime delle icone.

Sorgente: l'immagine del logo a pagina 2 del PDF di progetto, salvata come
p2_x3.png nella cartella corrente (con pymupdf: page.get_images +
doc.extract_image). Le icone in web/icons e assets/branding sono state
generate con la funzione icon(): 0.70 del lato per le icone normali, 0.56 per
le "maskable" (Android le ritaglia in cerchio).
"""
import sys
from PIL import Image

im = Image.open('p2_x3.png').convert('RGB')
box = (330, 150, 950, 730)
sym = im.crop(box)
w, h = sym.size
px = sym.load()
mask = Image.new('L', (w, h), 0)
mp = mask.load()
lo, hi = 115, 185

def excluded(X, Y):
    if Y > 668 and X < 390:          # "L" della scritta
        return True
    if Y > 712 and not (420 < X < 900):  # "e"/"o" della scritta
        return True
    return False

for y in range(h):
    for x in range(w):
        X, Y = x + box[0], y + box[1]
        if excluded(X, Y):
            continue
        m = max(px[x, y])
        mp[x, y] = 0 if m <= lo else (255 if m >= hi else int((m - lo) * 255 / (hi - lo)))
# Tiene solo le forme grandi (C, cuore, punto): via le macchie dell'alone.
from collections import deque
seen = [[False] * w for _ in range(h)]
for y0 in range(h):
    for x0 in range(w):
        if seen[y0][x0] or mp[x0, y0] < 40:
            continue
        comp, q = [], deque([(x0, y0)])
        seen[y0][x0] = True
        while q:
            x, y = q.popleft()
            comp.append((x, y))
            for nx, ny in ((x+1, y), (x-1, y), (x, y+1), (x, y-1)):
                if 0 <= nx < w and 0 <= ny < h and not seen[ny][nx] and mp[nx, ny] >= 40:
                    seen[ny][nx] = True
                    q.append((nx, ny))
        if len(comp) < 3000:
            for x, y in comp:
                mp[x, y] = 0
            print('rimossa macchia di', len(comp), 'pixel')
for y in range(h):          # residui sotto soglia attorno alle macchie
    for x in range(w):
        if mp[x, y] < 40:
            mp[x, y] = 0
bb = mask.getbbox()
sym, mask = sym.crop(bb), mask.crop(bb)
print('simbolo', sym.size, 'bbox', bb)
navy = (11, 31, 58)

def icon(size, fill):
    c = Image.new('RGB', (size, size), navy)
    s = fill * size / max(sym.size)
    nw, nh = round(sym.width * s), round(sym.height * s)
    c.paste(sym.resize((nw, nh), Image.LANCZOS), ((size - nw) // 2, (size - nh) // 2),
            mask.resize((nw, nh), Image.LANCZOS))
    return c

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else '.'
    icon(1024, 0.70).save(f'{out}/anteprima_icona.png')
    icon(1024, 0.56).save(f'{out}/anteprima_maskable.png')
