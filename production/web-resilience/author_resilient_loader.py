"""Generate a resilient loader from an existing immutable pack descriptor.
Does not modify game pack, original loader, release or saves.
"""
from pathlib import Path
import argparse,hashlib,re,json
ap=argparse.ArgumentParser()
ap.add_argument('loader',type=Path);ap.add_argument('out',type=Path)
ap.add_argument('--helper',type=Path,default=Path(__file__).with_name('web_part_fetcher.mjs'))
a=ap.parse_args();s=a.loader.read_text();helper=a.helper.read_text().replace('export function ','function ').replace('export async function ','async function ')
start=s.index(' const hex = b =>');end=s.index(' const stream = ',start)
s=s[:start]+helper+'\n const checked = makePartFetcher({fetchPart:fetchNative,base,digest:crypto.subtle.digest.bind(crypto.subtle)});\n'+s[end:]
for original,replacement in [
 ('Promise.all(patch.deltaParts.map(checked))','readOrderedParts(patch.deltaParts,checked,8)'),
 ('Promise.all(layer.parts.map(checked))','readOrderedParts(layer.parts,checked,8)')]:
 assert s.count(original)==1,original;s=s.replace(original,replacement)
old=a.loader.read_text()
for variable in ['patch','wasm']:
 extract=lambda t:json.loads(re.search(r' const '+variable+r' = (.*?);\n',t).group(1))
 assert extract(old)==extract(s)
a.out.mkdir(parents=True,exist_ok=True);b=s.encode();path=a.out/('pack-loader.'+hashlib.sha256(b).hexdigest()[:12]+'.js');path.write_bytes(b);print(path)
