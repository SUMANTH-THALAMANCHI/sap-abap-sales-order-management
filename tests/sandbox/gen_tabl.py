import re, glob, os
os.makedirs("src", exist_ok=True)
def parse(path):
    s = open(path).read()
    name = re.search(r"define table (\w+)", s).group(1).upper()
    text = re.search(r"@EndUserText.label : '([^']*)'", s).group(1)
    fields = []
    for m in re.finditer(r"^\s*(key\s+)?(\w+)\s*:\s*abap\.(\w+)(?:\((\d+)(?:,(\d+))?\))?\s*(not null)?;", s, re.M):
        key, fname, typ, ln, dec, nn = m.groups()
        fields.append((fname.upper(), bool(key), typ.upper(), ln, dec, bool(nn)))
    return name, text, fields
INT = {"CLNT":"C","NUMC":"C","CHAR":"C","DATS":"D","CUKY":"C","UNIT":"C","CURR":"P","QUAN":"P"}
def xml(name, text, fields):
    out = ['<?xml version="1.0" encoding="utf-8"?>','<abapGit version="v1.0.0" serializer="LCL_OBJECT_TABL" serializer_version="v1.0.0">',
           ' <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">','  <asx:values>','   <DD02V>',
           f'    <TABNAME>{name}</TABNAME>','    <DDLANGUAGE>E</DDLANGUAGE>','    <TABCLASS>TRANSP</TABCLASS>','    <CLIDEP>X</CLIDEP>',
           f'    <DDTEXT>{text}</DDTEXT>','    <CONTFLAG>A</CONTFLAG>','   </DD02V>','   <DD09L>',f'    <TABNAME>{name}</TABNAME>','    <AS4LOCAL>A</AS4LOCAL>','    <TABKAT>0</TABKAT>','    <TABART>APPL0</TABART>','    <BUFALLOW>N</BUFALLOW>','   </DD09L>','   <DD03P_TABLE>']
    for f, key, typ, ln, dec, nn in fields:
        if typ == "CLNT": ln = "3"
        if typ == "DATS": ln = "8"
        ln = int(ln); d = int(dec or 0)
        out.append('    <DD03P>')
        out.append(f'     <FIELDNAME>{f}</FIELDNAME>')
        if key: out.append('     <KEYFLAG>X</KEYFLAG>')
        out.append('     <ADMINFIELD>0</ADMINFIELD>')
        out.append(f'     <INTTYPE>{INT[typ]}</INTTYPE>')
        out.append(f'     <INTLEN>{ln*2:06d}</INTLEN>' if INT[typ]=="C" else (f'     <INTLEN>{(ln+2)//2:06d}</INTLEN>' if INT[typ]=="P" else '     <INTLEN>000016</INTLEN>'))
        if nn: out.append('     <NOTNULL>X</NOTNULL>')
        out.append(f'     <DATATYPE>{typ}</DATATYPE>')
        out.append(f'     <LENG>{ln:06d}</LENG>')
        if typ in ("CURR","QUAN"): out.append(f'     <DECIMALS>{d:06d}</DECIMALS>')
        out.append('    </DD03P>')
    out += ['   </DD03P_TABLE>','  </asx:values>',' </asx:abap>','</abapGit>']
    return "\n".join(out)
for p in sorted(glob.glob("../proj/src/tables/*.tabl.abap")):
    n,t,f = parse(p)
    open(f"src/{n.lower()}.tabl.xml","w").write(xml(n,t,f))
    print(n, len(f), "fields")
