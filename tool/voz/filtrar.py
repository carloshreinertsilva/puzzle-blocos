import sys,glob,re,unicodedata,difflib
from ouvir import Ouvido
n=lambda t:re.sub(r"[^a-z ]","",unicodedata.normalize("NFD",t.lower()).encode("ascii","ignore").decode()).replace("capy","capi").replace(" cap "," capi ")
alvo=n(sys.argv[1]); o=Ouvido(); r=[]
for a in sorted(glob.glob(sys.argv[2])):
    x=o(a); s=difflib.SequenceMatcher(None,alvo.split(),(n(x["texto"])+" ").replace(" cap "," capi ").split()).ratio()
    ph=x["ipa"].replace(" ",""); br=sum([bool(__import__("re").search("dʒi",ph[:14])), bool(__import__("re").search("(dʒ|dʒi)[eɐa]?",ph[8:26])), "maɪs" in ph or "mas" in ph or "mais" in ph])
    r.append((round(s,2),br,a,x["dur"],x["tom"],x["variacao"],x["texto"]))
for l in sorted(r,reverse=True): print(*l,sep=" | ")
