#!/usr/bin/env python3
"""Reproduce the review-only Photo Museum blueprint atlas (requires reportlab)."""
from pathlib import Path
from math import hypot, sqrt
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import A3, landscape
from reportlab.lib.colors import HexColor, Color, white
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle

OUT = Path(__file__).resolve().with_name('photo-museum-blueprints.pdf')
W, H = landscape(A3)
INK = HexColor('#213d50')
MUTED = HexColor('#58707b')
GRID = HexColor('#dfe7eb')
SKY = HexColor('#e2f2fa')
BLUE = HexColor('#3981a4')
ART = HexColor('#2b7861')
FLOOR = HexColor('#faf9f5')
SEAT = HexColor('#dfc9aa')
PLANT = HexColor('#d5e5d7')
STYLE = ParagraphStyle('note', fontName='Helvetica', fontSize=12,
                       leading=18, textColor=INK, spaceAfter=10)


def text(c, x, y, value, size=12, color=INK, bold=False, align='left'):
    c.setFillColor(color)
    c.setFont('Helvetica-Bold' if bold else 'Helvetica', size)
    method = c.drawCentredString if align == 'center' else c.drawString
    method(x, y, str(value))


def para(c, x, y, value, width=246):
    p = Paragraph(value, STYLE)
    _, h = p.wrap(width, 500)
    p.drawOn(c, x, y-h)
    return y-h-14


def page(c, number, title, subtitle):
    c.setFillColor(white)
    c.rect(0, 0, W, H, fill=1, stroke=0)
    text(c, 50, H-48, 'PHOTO MUSEUM  /  DESIGN PROPOSAL', 11, MUTED, True)
    text(c, 50, H-87, title, 28, INK, True)
    text(c, 50, H-114, subtitle, 12, MUTED)
    c.setStrokeColor(GRID)
    c.line(50, 67, W-50, 67)
    text(c, 50, 44, 'REVIEW DRAFT v2  |  12 NOV 2026  |  Dimensions in meters; not a runtime capture', 10, MUTED)
    text(c, W-95, 44, f'{number:02d} / 18', 11, MUTED)


def notes(c, items):
    y = H-165
    for head, body in items:
        text(c, 890, y, head.upper(), 11, ART, True)
        y = para(c, 890, y-12, body)
    assert y > 75, f'Notes overflow: {items[0][0]}'


def legend(c):
    y=92
    for x,col,label in [(60,ART,'Photo wall run'),(280,BLUE,'Roof opening overhead'),
                        (560,SEAT,'Bench'),(700,PLANT,'Sculpture / plant')]:
        c.setStrokeColor(col); c.setLineWidth(4)
        c.line(x,y,x+20,y)
        text(c,x+29,y-4,label,10,MUTED)


def line(c, a, b, color=INK, width=1):
    c.setStrokeColor(color); c.setLineWidth(width); c.line(*a,*b)


class Plan:
    def __init__(self,c,w,d,box=(95,155,690,515)):
        self.c=c; self.w=w; self.d=d
        bx,by,bw,bh=box
        self.s=min(bw/w,bh/d)
        self.x=bx+(bw-w*self.s)/2
        self.y=by+(bh-d*self.s)/2

    def point(self,x,z): return self.x+x*self.s,self.y+z*self.s

    def rect(self,x,z,w,d,fill=FLOOR,stroke=GRID,width=1):
        c=self.c;c.setFillColor(fill);c.setStrokeColor(stroke);c.setLineWidth(width)
        c.rect(*self.point(x,z),w*self.s,d*self.s,fill=1,stroke=1)

    def ln(self,x1,z1,x2,z2,color=INK,width=1):
        line(self.c,self.point(x1,z1),self.point(x2,z2),color,width)

    def label(self,x,z,value,size=11,color=INK):
        text(self.c,*self.point(x,z),value,size,color,align='center')

    def grid(self):
        self.rect(0,0,self.w,self.d)
        for x in range(3,int(self.w),3): self.ln(x,0,x,self.d,GRID,.5)
        for z in range(3,int(self.d),3): self.ln(0,z,self.w,z,GRID,.5)

    def roof(self,x,z,w,d,label_z=None):
        c=self.c;c.saveState();c.setDash(5,4)
        self.rect(x,z,w,d,SKY,BLUE,1)
        c.restoreState()
        self.label(x+w/2,z+d/2 if label_z is None else label_z,'SKYLIGHT',10,BLUE)

    def bench(self,x,z,w,d): self.rect(x,z,w,d,SEAT,MUTED,.6)

    def object(self,x,z,r,label):
        c=self.c;c.setFillColor(PLANT);c.setStrokeColor(ART);c.setLineWidth(1)
        c.circle(*self.point(x,z),r*self.s,fill=1,stroke=1)
        self.label(x,z-.12,label,10,ART)

    def wall(self,side,portals,display=True):
        length=self.w if side in 'NS' else self.d
        cuts=sorted((p-span/2+.1,p+span/2-.1) for p,span in portals)
        sections=[];last=0
        for a,b in cuts:
            sections.append((last,a));last=b
        sections.append((last,length))
        for a,b in sections:
            if b<=a: continue
            if side=='N': self.ln(a,self.d,b,self.d,INK,max(2,self.s*.2))
            if side=='S': self.ln(a,0,b,0,INK,max(2,self.s*.2))
            if side=='W': self.ln(0,a,0,b,INK,max(2,self.s*.2))
            if side=='E': self.ln(self.w,a,self.w,b,INK,max(2,self.s*.2))
            aa=a+.75;bb=b-.75
            if display and bb-aa>=1.5:
                if side=='N': self.ln(aa,self.d-.35,bb,self.d-.35,ART,3)
                if side=='S': self.ln(aa,.35,bb,.35,ART,3)
                if side=='W': self.ln(.35,aa,.35,bb,ART,3)
                if side=='E': self.ln(self.w-.35,aa,self.w-.35,bb,ART,3)
        for p,span in portals:
            if side=='N': text(self.c,self.point(p,self.d)[0],self.point(p,self.d)[1]+13,{3:'A3',6:'A6',1.4:'D1.2'}.get(span,f'P{span}'),10,BLUE,align='center')
            if side=='S': text(self.c,self.point(p,0)[0],self.y-16,{3:'A3',6:'A6',1.4:'D1.2'}.get(span,f'P{span}'),10,BLUE,align='center')
            if side=='W': text(self.c,self.x+16,self.point(0,p)[1],{3:'A3',6:'A6',1.4:'D1.2'}.get(span,f'P{span}'),10,BLUE,align='center')
            if side=='E': text(self.c,self.x+self.w*self.s-16,self.point(0,p)[1],{3:'A3',6:'A6',1.4:'D1.2'}.get(span,f'P{span}'),10,BLUE,align='center')

    def dims(self):
        a=(self.x,self.y-32);b=(self.x+self.w*self.s,self.y-32)
        line(self.c,a,b,MUTED,.7)
        for p in [a,b]:line(self.c,(p[0],p[1]-4),(p[0],p[1]+4),MUTED,.7)
        text(self.c,(a[0]+b[0])/2,a[1]-16,f'{self.w:g} m nominal',11,MUTED,align='center')
        a=(self.x-32,self.y);b=(self.x-32,self.y+self.d*self.s)
        line(self.c,a,b,MUTED,.7)
        for p in [a,b]:line(self.c,(p[0]-4,p[1]),(p[0]+4,p[1]),MUTED,.7)
        self.c.saveState();self.c.translate(a[0]-10,(a[1]+b[1])/2);self.c.rotate(90)
        text(self.c,0,0,f'{self.d:g} m nominal',11,MUTED,align='center');self.c.restoreState()


ROOMS=[
 dict(id='A0',name='Arrival Hall',w=12,d=12,h=6,cap='0-8',ports={'S':[(6,3)],'N':[(6,3)]},
      sky=[(3,3,6,6)],benches=[(2,4,1,3),(9,4,1,3)],objects=[],
      desc='A finished welcome room even with no photos. Side-wall directory; level onward route.',
      detail='A 6 x 6 m opening frames blue sky. Selected arrival pictures count toward the first exhibition cycle.'),
 dict(id='G1',name='Cabinet Gallery',w=12,d=18,h=4.5,cap='12-20',ports={'S':[(6,3)],'N':[(6,3)],'E':[(9,3)]},
      sky=[],benches=[(4,5,1,3),(7,10,1,3)],objects=[],
      desc='Small collections, portraits and personal sequences. End portals; optional midpoint loop connection.',
      detail='Closed ceiling baseline; optional roof-light variant later. Fewer photos get wider spacing, not empty frames.'),
 dict(id='G2',name='Long Gallery',w=12,d=30,h=6,cap='24-40',ports={'S':[(6,3)],'N':[(6,3)],'E':[(15,3)],'W':[(15,3)]},
      sky=[(4.5,6,3,18)],benches=[(4,5,1,4),(7,21,1,4)],objects=[],
      desc='Long, uninterrupted photo sequences with a clear cross-aisle at optional side connections.',
      detail='3 x 18 m roof-light strip. Group frames along the wall; keep benches away from side-portal approaches.'),
 dict(id='G3',name='Grand Skylight Hall',w=24,d=36,h=9,cap='56-80',ports={'S':[(12,6)],'N':[(12,6)],'W':[(18,3)],'E':[(18,3)]},
      sky=[(9,6,6,9),(9,21,6,9)],benches=[(9,3,3,1),(12,32,3,1)],objects=[],
      fins=[(6,6,15),(6,21,30),(18,6,15),(18,21,30)],
      desc='The signature large gallery. Four 9 m display fins add hanging space while leaving a broad central route.',
      detail='9 m ceiling; two 6 x 9 m skylights. Fins rise only 3 m. About 5.8 m clear across their central break.'),
 dict(id='G4',name='Sky Court',w=18,d=18,h=9,cap='16-28',ports={'S':[(9,3)],'N':[(9,3)],'E':[(9,3)],'W':[(9,3)]},
      sky=[(4.5,4.5,9,9)],benches=[(3,5,3,1),(12,12,3,1)],objects=[(12,6,1.2,'T/S')],
      desc='A recurring blue-sky landmark and local loop junction. Choose an indoor tree OR a major sculpture.',
      detail='9 x 9 m sky opening above a 9 m volume. Offset the focal object so both central axes remain walkable.'),
 dict(id='G5',name='Sculpture Gallery',w=18,d=24,h=6,cap='20-32',ports={'S':[(9,3)],'N':[(9,3)],'E':[(12,3)],'W':[(12,3)]},
      sky=[(3,9,3,6),(12,9,3,6)],benches=[(4,4,3,1),(11,19,3,1)],objects=[(5,10,1,'S'),(13,15,1,'S')],
      desc='Perimeter photography and a small collection of stationary sculptures or vases on plinths.',
      detail='6 m ceiling with two 3 x 6 m sky openings. Keep clear viewing aprons at photo walls and around objects.'),
 dict(id='G6',name='Panorama Gallery',w=12,d=24,h=6,cap='8-16',ports={'S':[(6,3)],'N':[(6,3)],'E':[(12,3)],'W':[(12,3)]},
      sky=[(4.5,6,3,12)],benches=[(4,5,1,4),(7,15,1,4)],objects=[],
      desc='Large landscape prints and long panoramas. Open floor gives comfortable viewing distance.',
      detail='No display fins. Preserve extreme ratios and reserve whole wall runs when a single image needs them.'),
 dict(id='J0',name='Junction / Rest Hall',w=9,d=9,h=4.5,cap='0-4',ports={'S':[(4.5,3)],'N':[(4.5,3)],'E':[(4.5,3)],'W':[(4.5,3)]},
      sky=[],benches=[(1,1,2.4,.8)],objects=[(7,7,.6,'P')],
      desc='A legible junction, short rest and optional room-number marker. Close unused sockets completely.',
      detail='4.5 m ceiling. Preserve the cross-route. Art is optional; this room is not a photo-capacity workhorse.'),
]


def room_page(c,n,r):
    page(c,n,f"{r['id']}  /  {r['name']}",f"{r['w']} x {r['d']} m nominal  |  {r['h']} m ceiling  |  {r['cap']} photos, estimated")
    p=Plan(c,r['w'],r['d']);p.grid()
    for rect in r['sky']:p.roof(*rect,label_z=26 if r.get('arcades') else None)
    for rect in r['benches']:p.bench(*rect)
    for obj in r['objects']:p.object(*obj)
    for x,a,b in r.get('fins',[]):
        p.ln(x,a,x,b,INK,max(2,p.s*.2))
        p.ln(x-.25,a+.6,x-.25,b-.6,ART,3)
        p.ln(x+.25,a+.6,x+.25,b-.6,ART,3)
    if r.get('arcades'):
        for x in [6,12]:
            for z in [0,6,12,18,24,30]:
                a=max(0,z-.6); b=min(r['d'],z+.6)
                p.rect(x-.6,a,1.2,b-a,INK,INK)
            p.c.saveState();p.c.setDash(3,3)
            p.ln(x,0,x,r['d'],MUTED,1);p.c.restoreState()
        p.label(9,15,'CLEAR CROSS-AISLE',9,ART)
    for side in 'NSEW':p.wall(side,r['ports'].get(side,[]),not (r.get('arcades') and side in 'NS'))
    if r.get('arcades'):
        for z in [.35,r['d']-.35]:
            for a,b in [(.85,4.65),(13.35,17.15)]:p.ln(a,z,b,z,ART,3)
    p.dims()
    notes(c,[('Intent',r['desc']),('Architecture',r['detail']),('Plan convention','Fine grid = 3 m. Dimensions are wall centerlines; 0.20 m walls reduce clear dimensions by 0.20 m.'),('Sockets','A3: 2.8 m wide, 3 m minimum headroom. A6: 5.8 m wide, 4.5 m minimum. Arched crowns rise above these rectangles; see sheet 16.'),('Display rule','Green runs reserve eligible hanging space. Actual frame packing determines final capacity; no stretched or cropped images.')])
    legend(c);c.showPage()


def cover(c):
    page(c,1,'White galleries, open sky','Architectural intent  /  diagrammatic cutaway, not a finished material render')
    # Parallel projection: a deliberately open front shows tall walls and the roof lantern.
    def P(x,z,y):return (125+x*19+z*9,180+z*9+y*27)
    def poly(coords,fill,stroke=INK):
        q=c.beginPath();q.moveTo(*P(*coords[0]))
        for a in coords[1:]:q.lineTo(*P(*a))
        q.close();c.setFillColor(fill);c.setStrokeColor(stroke);c.setLineWidth(.8);c.drawPath(q,fill=1,stroke=1)
    poly([(0,0,0),(24,0,0),(24,18,0),(0,18,0)],FLOOR)
    for x in range(3,24,3):line(c,P(x,0,0),P(x,18,0),GRID,.7)
    for z in range(3,18,3):line(c,P(0,z,0),P(24,z,0),GRID,.7)
    poly([(0,18,0),(24,18,0),(24,18,9),(0,18,9)],HexColor('#f1f3f2'))
    poly([(0,0,0),(0,18,0),(0,18,9),(0,0,9)],HexColor('#e6ecec'))
    # Roof ring; a large center opening remains visibly blue.
    poly([(0,0,9),(24,0,9),(24,3,9),(0,3,9)],white)
    poly([(0,15,9),(24,15,9),(24,18,9),(0,18,9)],white)
    poly([(0,3,9),(4.5,3,9),(4.5,15,9),(0,15,9)],white)
    poly([(19.5,3,9),(24,3,9),(24,15,9),(19.5,15,9)],white)
    poly([(4.5,3,9),(19.5,3,9),(19.5,15,9),(4.5,15,9)],SKY,BLUE)
    # Cloud symbols communicate a sky aperture without pretending to be a photograph.
    for x,z in [(8,6),(14,10)]:
        cx,cy=P(x,z,9);c.setFillColor(white)
        for dx,dy,r in [(-15,0,13),(0,7,18),(17,1,12)]:c.circle(cx+dx,cy+dy,r,fill=1,stroke=0)
    for x,w in [(3,2.4),(7.5,2),(12,2.4),(17,3)]:
        poly([(x,17.9,.9),(x+w,17.9,.9),(x+w,17.9,2.5),(x,17.9,2.5)],white,ART)
        poly([(x+.15,17.85,1.05),(x+w-.15,17.85,1.05),(x+w-.15,17.85,2.35),(x+.15,17.85,2.35)],HexColor('#bdd4cf'),ART)
    poly([(8,6,.45),(12,6,.45),(12,7,.45),(8,7,.45)],SEAT)
    text(c,125,130,'7 gallery families  /  3 m planning grid  /  level circulation  /  4.5-9 m ceilings',12,MUTED)
    notes(c,[('Atmosphere','White mineral walls, pale marble, arched entryways, quiet frames, blue sky and soft clouds.'),('Big rooms first','Grand Hall: 24 x 36 m, 9 m high. Sky Court: 18 x 18 m, 9 m high. Smaller galleries create rhythm.'),('One purpose','A museum for the supplied photographs. Statues, plants and architecture support the collection.'),('Scope','Review-only designs. Actual materials, source geometry, lighting, stereo quality and performance require a later playable slice.'),('Reading the atlas','Plans, arched portals/arcade, discreet service rooms, skylights and frame elevations. Capacity figures are estimates.')])
    c.showPage()


def wing(c):
    page(c,2,'One connected exhibition wing','Two local loops around a clear spine  /  108 x 108 m planning envelope')
    p=Plan(c,108,108,box=(100,145,665,535));p.grid()
    # Coordinates are shifted +12 m from the proposal's illustrative world origin.
    corridors=[(57,12,6,12),(30,30,21,6),(18,39,6,21),(36,63,12,6),
               (57,42,6,6),(69,30,12,6),(87,45,6,15),(72,63,6,6),(57,84,6,24)]
    for rect in corridors:p.rect(*rect,fill=HexColor('#e9eff2'),stroke=MUTED,width=.8)
    rooms=[('A0',54,0,12,12),('G4',51,24,18,18),('G1',12,27,18,12),
           ('G2',6,60,30,12),('G3',48,48,24,36),('G5',81,21,18,24),('G6',78,60,24,12)]
    for name,x,z,w,d in rooms:
        p.rect(x,z,w,d,fill=FLOOR,stroke=INK,width=1.5)
        p.label(x+w/2,z+d/2,name,12)
    for rect in [(56,29,8,8),(57,54,6,9),(57,69,6,9)]:
        p.c.saveState();p.c.setDash(3,2);p.rect(*rect,fill=SKY,stroke=BLUE);p.c.restoreState()
    # Open each connection where it meets a room. Lines identify socket locations.
    for x,z,vertical in [(60,12,False),(60,24,False),(51,33,True),(30,33,True),
                          (21,39,False),(21,60,False),(36,66,True),(48,66,True),
                          (60,42,False),(60,48,False),(69,33,True),(81,33,True),
                          (90,45,False),(90,60,False),(78,66,True),(72,66,True),(60,84,False)]:
        if vertical:p.ln(x,z-1.4,x,z+1.4,HexColor('#e9eff2'),3)
        else:p.ln(x-1.4,z,x+1.4,z,HexColor('#e9eff2'),3)
    # Optional service pockets sit outside the public-room footprints.
    for label,x,z,w,d in [('S1',24,45,6,3),('S3',81,48,6,6)]:
        p.rect(x,z,w,d,HexColor('#e4e5e0'),MUTED,.8)
        p.label(x+w/2,z+d/2,label,8,MUTED)
    p.ln(24,45.9,24,47.1,white,2)
    p.ln(87,50.4,87,51.6,white,2)
    p.label(60,110,'NEXT WING',11,BLUE)
    p.label(60,-4,'ARRIVAL',11,BLUE)
    notes(c,[('Main spine','Arrival -> Sky Court -> Grand Hall -> next wing. Directory travel provides a direct route to any assigned photo.'),('Left loop','Court -> Cabinet -> Long Gallery -> Grand Hall. The illustrated long connector can receive a rest bay.'),('Right loop','Court -> Sculpture Gallery -> Panorama Gallery -> Grand Hall.'),('Service pockets','S1/S3 mark two candidate positions, not a promise both pass spacing. Public circulation stays independent. G7 needs its own fitted wing variant.'),('Important','This is a connected planning diagram. Exact socket width adapters and wall ownership are resolved in the realization pass. No room overlaps; shared portal boundaries are intentional.')])
    c.showPage()


def connectors(c):
    page(c,11,'Connector and socket kit','Level thresholds  /  matched clearances  /  one owner per shared boundary')
    configs=[('C1  Straight',6,12,{'N':[(3,3)],'S':[(3,3)]},(80,385,220,235)),
             ('C2  Wide transition',6,6,{'N':[(3,6)],'S':[(3,3)]},(370,420,235,170)),
             ('C3  Elbow / junction',9,9,{'S':[(4.5,3)],'E':[(4.5,3)]},(650,420,180,170))]
    for title,w,d,ports,box in configs:
        p=Plan(c,w,d,box);p.grid()
        for side in 'NSEW':p.wall(side,ports.get(side,[]),False)
        text(c,box[0]+box[2]/2,box[1]-42,title,12,INK,True,'center')
    text(c,90,295,'SHARED PORTAL / PLAN DETAIL',12,ART,True)
    # Wall thickness and reveal ownership are diagrammatic at enlarged scale.
    c.setFillColor(HexColor('#e6ecec'));c.setStrokeColor(INK)
    for x in [100,520]:c.rect(x,185,150,32,fill=1,stroke=1)
    line(c,(250,201),(520,201),BLUE,1)
    text(c,385,235,'A3 / P3: 2.8 m clear opening',13,BLUE,align='center')
    text(c,100,155,'0.20 m wall thickness; finished reveals stop at the neighbor face.',11,MUTED)
    text(c,100,132,'No overlapping caps, duplicate floor strips or threshold collision lips.',11,MUTED)
    notes(c,[('Socket data','Position, outward normal, P3/P6 class, floor level, clear height and compatible neighbor types.'),('A3 / P3','3 m planning span; 2.8 m width; 3 m spring line; 3.9 m crown. Fits a 4.5 m host.'),('A6 / P6','6 m span; 5.8 m width; 4.5 m spring line; 5.6 m crown. Needs a 6 m host on both sides.'),('Ceiling','Normal connectors: 4.5 m. The wide A6-to-A3 adapter is 6 m high; step the roof only beyond the arch, never through its crown.'),('Gate','Assert collision clearance, then inspect both-side oblique and translated source GPU views of each join.')])
    c.showPage()


def section(c):
    page(c,12,'Sky Court / section through roof opening','18 m nominal room  /  9 m ceiling  /  9 m skylight aperture')
    x0,y0,s=100,245,38
    def P(x,y):return x0+x*s,y0+y*s
    def box(x,y,w,h,fill):
        c.setFillColor(fill);c.setStrokeColor(INK);c.rect(*P(x,y),w*s,h*s,fill=1,stroke=1)
    c.setFillColor(SKY);c.rect(x0, y0+9*s,18*s,2.2*s,fill=1,stroke=0)
    for x in [6,11]:
        cx,cy=P(x,10.1);c.setFillColor(white)
        for dx,dy,r in [(-14,0,11),(0,6,15),(15,0,10)]:c.circle(cx+dx,cy+dy,r,fill=1,stroke=0)
    box(0,-.3,18,.3,HexColor('#e8e5df'))
    box(0,0,.2,9,HexColor('#ecefee'));box(17.8,0,.2,9,HexColor('#ecefee'))
    box(0,9,4.5,.35,white);box(13.5,9,4.5,.35,white)
    box(4.3,9,.2,.75,white);box(13.5,9,.2,.75,white)
    line(c,P(4.5,9.38),P(13.5,9.38),BLUE,1)
    text(c,*P(9,9.65),'9 m sky opening',12,BLUE,align='center')
    for x in [2,5,12,15]:box(x,.9,1.5,1.2,HexColor('#d6e5df'))
    box(10,0,.9,1,white)
    c.setFillColor(PLANT);c.circle(*P(10.45,2.0),.65*s,fill=1,stroke=0)
    # A person and viewing height reference.
    line(c,P(7,.1),P(7,1.4),INK,2);c.setStrokeColor(INK);c.circle(*P(7,1.6),.13*s,stroke=1,fill=0)
    line(c,P(6.7,.1),P(7,.7),INK,2);line(c,P(7.3,.1),P(7,.7),INK,2)
    for a,b in [(4.8,7.8),(13.2,10.2)]:line(c,P(a,8.9),P(b,.2),HexColor('#d8c995'),1)
    line(c,P(-.7,0),P(-.7,9),MUTED,.8)
    text(c,65,y0+4.5*s,'9 m',11,MUTED)
    text(c,100,180,'Roof and walls close completely; openings reveal sky, not unloaded neighboring rooms.',12,MUTED)
    text(c,100,156,'Optional glazing later. Baseline: visible sky, controlled room fill and limited wall-wash lights.',12,MUTED)
    notes(c,[('Sky','One world-space blue sky with soft clouds. Start static; no weather or time-of-day cycle.'),('Light','Sky visibility and interior illumination are separate. Test roof shadows, wall fill and photo whites together.'),('Material','Honed pale marble, subtle white plaster, restrained reflection. Avoid mirror floors and glowing photos.'),('Roof edge','Provide slab thickness, closed reveals and a curb/parapet. Check tall-to-low adjacency sightlines.'),('VR','No head-locked sky, aggressive cloud motion or required volumetric effect. Stereo and headset performance need actual review.')])
    c.showPage()


def frames(c):
    page(c,13,'Frame families and aspect-ratio rules','Picture, mat and rail are separate  /  fit without stretching or automatic cropping')
    x0,y0,s=90,300,135
    line(c,(70,y0),(825,y0),INK,1)
    line(c,(70,y0+1.5*s),(825,y0+1.5*s),GRID,1)
    text(c,90,650,'1.50 m picture center reference (horizontal guide)',11,MUTED)
    specs=[('Landscape 3:2',110,1.8,1.2,INK),('Portrait 2:3',430,.8,1.2,HexColor('#b89e78')),
           ('Square 1:1',655,1.0,1.0,MUTED)]
    for label,x,iw,ih,color in specs:
        cy=y0+1.5*s;bw=(iw+.2)*s;bh=(ih+.2)*s
        c.setFillColor(color);c.rect(x,cy-bh/2,bw,bh,fill=1,stroke=0)
        c.setFillColor(white);c.rect(x+5,cy-bh/2+5,bw-10,bh-10,fill=1,stroke=0)
        c.setFillColor(HexColor('#c5dcd3'));c.rect(x+.1*s,cy-ih*s/2,iw*s,ih*s,fill=1,stroke=0)
        text(c,x+bw/2,270,label,12,INK,align='center')
    text(c,90,220,'Panorama: reserve a long wall run and preserve its original shape.',12,INK)
    c.setFillColor(INK);c.rect(90,145,690,55,fill=1,stroke=0)
    c.setFillColor(white);c.rect(96,151,678,43,fill=1,stroke=0)
    c.setFillColor(HexColor('#c5dcd3'));c.rect(106,159,658,27,fill=1,stroke=0)
    notes(c,[('First finishes','White gallery frame, thin black metal and pale oak. Keep a coherent finish per room or collection.'),('Fit rule','Use oriented pixel dimensions. Scale the whole image uniformly into the available inner bounds; build the mat and rails around that result.'),('Eye line','Typical image center: 1.50 m. Tall pictures can shift upward to preserve bottom clearance. Review seated viewing.'),('Wall packing','Subtract portals/corners first. Reserve viewing aprons, gaps and labels; place props afterward.'),('Depth','Separate image, mat and backing physically. Omit glass in the first VR baseline. Finish backs and rail corners.')])
    c.showPage()


def scaling(c):
    page(c,14,'Collection size changes the exhibition','Small collections stay intentional  /  large collections gain wings, not crowded walls')
    def node(x,y,w,h,label,sub,fill=FLOOR):
        c.setFillColor(fill);c.setStrokeColor(INK);c.setLineWidth(1);c.rect(x,y,w,h,fill=1,stroke=1)
        text(c,x+w/2,y+h/2+6,label,13,INK,True,'center')
        text(c,x+w/2,y+h/2-15,sub,10,MUTED,align='center')
    text(c,80,655,'FEW PHOTOS / 1-12',12,ART,True)
    node(80,540,150,80,'A0','arrival + directory')
    node(300,520,210,120,'G1','one carefully hung room')
    line(c,(230,580),(300,580),BLUE,3)
    text(c,80,475,'MID-SIZE / EXAMPLE 100 PHOTOS',12,ART,True)
    for x,label,sub in [(80,'G1','16 photos'),(270,'G2','32 photos'),(460,'G3','52 photos')]:
        node(x,365,150,75,label,sub)
    for x in [230,420]:line(c,(x,402),(x+40,402),BLUE,3)
    text(c,80,310,'LARGE / THOUSANDS',12,ART,True)
    for x,label,sub in [(80,'WING 01','rooms + local loop'),(310,'WING 02','rooms + local loop'),(540,'WING 03','rooms + local loop')]:
        node(x,200,180,75,label,sub,SKY)
    for x in [260,490,720]:line(c,(x,238),(x+50,238),BLUE,3)
    text(c,80,150,'Only nearby rooms and appropriately sized photo textures stay resident.',12,MUTED)
    notes(c,[('Zero photos','Keep a finished arrival room with folder instructions. No empty procedural maze.'),('Coverage','Allocate every accepted photo once before repeats. Directory lookup maps photo IDs to stable rooms and slots.'),('Endless walk','After the unique collection, label subsequent exhibition cycles clearly. Collection Walk can end at a return lounge.'),('Memory','Whole-library metadata is cheap compared with decoded images. Use bounded decode jobs, upload queues and a byte-counted texture cache.'),('Next review','Approve the room direction and initial free-commercial asset set, then build A0 + G1 + G4 with representative supplied photos.')])
    c.showPage()



ARCADE = dict(id='G7',name='Arcade Gallery',w=18,d=30,h=6,cap='36-52',
    ports={'S':[(9,3)],'N':[(9,3)],'E':[(15,3)],'W':[(15,3)]},
    sky=[(7.5,3,3,24)],benches=[(2.5,7,.8,3),(14.7,20,.8,3)],objects=[],arcades=True,
    desc='Two longitudinal arcades frame the main aisle. Outer walls remain the principal photo surfaces; no pictures on curved intrados.',
    detail='1.2 m square piers at 6 m stations; 4.8 m clear arch bays. Central aisle is 4.8 m clear. The cross-axis at z=15 lies BETWEEN piers.')


def arch_opening(c,x,y,width,spring,rise,scale,label,wall_height,wall=True):
    if wall:
        c.setFillColor(FLOOR);c.setStrokeColor(GRID)
        c.rect(x-.4*scale,y,(width+.8)*scale,wall_height*scale,fill=1,stroke=1)
    radius=((width/2)**2+rise**2)/(2*rise)
    center_y=spring+rise-radius
    path=c.beginPath();path.moveTo(x,y);path.lineTo(x,y+spring*scale)
    for i in range(61):
        local_x=-width/2+width*i/60
        arch_y=center_y+sqrt(max(0,radius*radius-local_x*local_x))
        path.lineTo(x+(local_x+width/2)*scale,y+arch_y*scale)
    path.lineTo(x+width*scale,y);path.close()
    c.setFillColor(SKY);c.setStrokeColor(INK);c.setLineWidth(2)
    c.drawPath(path,fill=1,stroke=1)
    c.saveState();c.setDash(4,3)
    line(c,(x,y+spring*scale),(x+width*scale,y+spring*scale),BLUE,.8)
    c.restoreState()
    text(c,x+width*scale/2,y-24,label,12,INK,True,'center')
    text(c,x+width*scale/2,y+wall_height*scale+14,
         f'{width:g} wide / spring {spring:g} / crown {spring+rise:g} m',11,BLUE,align='center')


def arches(c):
    page(c,16,'Arched entryways and gallery rhythm','Full-width minimum headroom stays explicit  /  circular segmental portals and semicircular arcade bays')
    arch_opening(c,112,405,2.8,3,.9,48,'A3 / everyday gallery portal',4.5)
    arch_opening(c,405,405,5.8,4.5,1.1,37,'A6 / grand portal',6)
    text(c,85,360,'G7 ARCADE / LONGITUDINAL ELEVATION',12,ART,True)
    c.setFillColor(FLOOR);c.setStrokeColor(GRID)
    c.rect(110-1.2*34,115,(3*4.8+4*1.2)*34,6*34,fill=1,stroke=1)
    for i in range(3):
        x=110+i*6*34
        arch_opening(c,x,115,4.8,3,2.4,34,'4.8 m bay / 1.2 m piers',6,False)
    notes(c,[('Preferred entry','A3 is the default public opening profile. A6 marks the Grand Hall and important transitions. Flat portals remain valid deliberate variants.'),
        ('Host envelope','A3 fits 4.5 m ceilings; A6 needs 6 m. The 0.20 m reveal/ring stays within the host. Both neighbors must accept the SAME arch profile.'),
        ('Gallery arches','G7 repeats semicircular 4.8 m bays: spring 3 m, crown 5.4 m, piers 1.2 m. Arches are geometry above the viewing band.'),
        ('Photo priority','Preserve broad flat display walls. G2/G5 may use restrained pilasters and upper arches between hanging groups; re-pack photos after reservations.'),
        ('Build gate','Closed intrados and spandrels; no duplicate caps or invisible box across an opening. Inspect seams from both sides and translated oblique views.')])
    c.showPage()


SERVICE = [
    dict(id='S1',name='Frame / general store',w=3,d=6,props=[(.1,.5,.45,4.8),(2.45,.5,.45,4.8)],detail='0.45 m shelves; 1.9 m clear aisle'),
    dict(id='S2',name='Cleaner closet',w=3,d=3,props=[(.1,2,.9,.8),(1.4,2,.8,.8)],detail='Sink + cupboard; clear 1.5 m turn'),
    dict(id='S3',name='Utility / electrical',w=6,d=6,props=[(.1,1,.6,4.4),(4.5,3,1.2,2)],detail='Cabinets / AHU; no hazards or puzzles'),
    dict(id='S4',name='Exhibit preparation',w=6,d=9,props=[(.1,1,.45,7),(3.1,3,.9,2.4)],detail='Fixed worktable; protected 1.8 m routes'),
]


def service_kit(c):
    page(c,17,'Storage and behind-the-scenes room kit','Sparse optional branches  /  clean functional finishes  /  same floor level as the galleries')
    boxes=[(85,470,320,170),(465,470,320,170),(85,155,320,185),(465,155,320,185)]
    for room,box in zip(SERVICE,boxes):
        p=Plan(c,room['w'],room['d'],box);p.grid()
        for rect in room['props']:p.rect(*rect,fill=HexColor('#d8dedb'),stroke=MUTED)
        for side in 'NSEW':p.wall(side,[(room['w']/2,1.4)] if side=='S' else [],False)
        text(c,box[0]+box[2]/2,box[1]+box[3]+20,f"{room['id']} / {room['name']}",13,INK,True,'center')
        text(c,box[0]+box[2]/2,box[1]-38,f"{room['w']} x {room['d']} m nominal / 3 m ceiling",11,MUTED,align='center')
        text(c,box[0]+box[2]/2,box[1]-57,room['detail'],10,MUTED,align='center')
    notes(c,[('Entrance','D1.2 = 1.2 m finished clear width, 2.4 m height. Plain solid door, small label, level threshold. Swing toward a reserved blank wall.'),
        ('Discovery','Place off a side return, short vestibule or secondary connector. Hidden from the main sightline, but visible and usable when approached.'),
        ('Lighting','Steady neutral light, white paint and pale concrete. No flicker, pitch-black rooms, ominous writing or surprise events.'),
        ('Navigation','Public routes never pass through service rooms. Service branches hold no required photographs; doors have no keys or puzzle locks.'),
        ('Proportions','All footprints use the 3 m grid. Lower ceilings are sealed from tall public rooms. Pipework stays out of head/controller clearance.')])
    c.showPage()


SERVICE_CLUSTER=[('Public connector',0,12,24,6),('Vestibule',18,6,3,6),
                 ('Service passage',6,6,12,3),('S1',3,6,3,6),('S2',9,3,3,3),('S3',12,0,6,6)]


def service_placement(c):
    page(c,18,'Discreet service access / placement rules','An optional support cluster behind a connector  /  visitors can always continue along the public route')
    p=Plan(c,24,18,box=(90,170,690,480))
    p.rect(0,0,24,18,white,GRID)
    for label,x,z,w,d in SERVICE_CLUSTER:
        fill=SKY if label=='Public connector' else HexColor('#e4e5e0')
        p.rect(x,z,w,d,fill,INK,1.2)
        p.label(x+w/2,z+d/2,label,10)
    for x,z,horizontal in [(19.5,12,True),(18,7.5,False),(6,7.5,False),(10.5,6,True),(15,6,True)]:
        if horizontal:p.ln(x-.6,z,x+.6,z,white,4)
        else:p.ln(x,z-.6,x,z+.6,white,4)
    p.ln(1,15,23,15,BLUE,2)
    p.label(12,16.5,'PUBLIC ROUTE CONTINUES',11,BLUE)
    p.label(19.5,11,'D1.2',9,MUTED)
    p.label(9,1.5,'UNALLOCATED',9,MUTED)
    text(c,95,135,'Detail is a rare cluster variant; the wing example uses smaller individual pockets.',11,MUTED)
    notes(c,[('Seeded variation','Evaluate predeclared side sockets after the public graph fits, before photo packing. Use a stable seed + wing + socket ID; revisits never reroll.'),
        ('Suggested rarity','Start with 25% of eligible sockets; cap at TWO service pockets per large wing. A pocket may hold 1-3 support rooms; target 4-8 public rooms between entries.'),
        ('Floor-area cap','Service rooms + their dedicated passages use at most 8% of planned public floor area. Tiny collections get zero or one modest store, not a service maze.'),
        ('Reject, do not force','Reject footprints overlapping galleries, roof apertures, wing seams, display aprons or exit approaches. An unfittable service branch is omitted.'),
        ('Review gate','Prove public connectivity, deterministic absence/presence, saved door state, collision/swing clearance and bounded streaming. These are proposed rules, not measured probabilities.')])
    c.showPage()


def validate():
    for r in [*ROOMS, ARCADE]:
        assert r['w']%3==r['d']%3==0
        for side,ports in r['ports'].items():
            length=r['w'] if side in 'NS' else r['d']
            for center,span in ports:assert 0<=center-span/2 and center+span/2<=length
        for x,z,w,d in r['sky']+r['benches']:
            assert 0<=x and 0<=z and x+w<=r['w'] and z+d<=r['d']
    assert len(ROOMS)==8
    for room in SERVICE:
        assert room['w']%3==room['d']%3==0
        for x,z,w,d in room['props']:
            assert x>=0 and z>=0 and x+w<=room['w']-.1+1e-6 and z+d<=room['d']-.1+1e-6
    for i,(_,x,z,w,d) in enumerate(SERVICE_CLUSTER):
        assert 0<=x and 0<=z and x+w<=24 and z+d<=18
        for _,a,b,c,e in SERVICE_CLUSTER[:i]:
            assert min(x+w,a+c)<=max(x,a) or min(z+d,b+e)<=max(z,b), 'Service plan overlap'
    for width,spring,rise,host in [(2.8,3,.9,4.5),(5.8,4.5,1.1,6),(4.8,3,2.4,6)]:
        assert spring+rise+.2<host, 'Arch ring must fit below host ceiling'
    assert 12+.6 < 13.5 and 18-.6 > 16.5, 'G7 central cross-aisle misses piers'


if __name__=='__main__':
    validate()
    c=canvas.Canvas(str(OUT),pagesize=(W,H),pageCompression=1,invariant=1)
    c.setTitle('Photo Museum - architectural blueprint atlas')
    c.setAuthor('Photo Museum project')
    cover(c);wing(c)
    for i,r in enumerate(ROOMS,3):room_page(c,i,r)
    connectors(c);section(c);frames(c);scaling(c)
    room_page(c,15,ARCADE);arches(c);service_kit(c);service_placement(c);c.save()
    print(f'Created 18-page atlas: {OUT}')
