"""Écran titre, logo, étoiles et icône du jeu."""
import sys; sys.path.insert(0,'.')
from kit import *; import machines as M, items as IT, numpy as np, cv2
out=sys.argv[1]; font=sys.argv[2]; what=sys.argv[3:]; os.makedirs(out,exist_ok=True)
def outline(im,w=9,col=(27,36,50)):
    a=np.array(im); al=a[...,3]; k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*w+1,2*w+1)); d=cv2.GaussianBlur(cv2.dilate(al,k),(5,5),0); t=al[...,None]/255.
    o=np.zeros_like(a); o[...,:3]=(a[...,:3]*t+np.array(col)*(1-t)).astype(np.uint8); o[...,3]=d; return Image.fromarray(o)
reset(); studio(48); sc=bpy.context.scene
if 'star' in what:
    pts=[]
    for i in range(10):
        a=math.pi/2+i*math.pi/5; r=.44 if i%2==0 else .235; pts.append((r*math.cos(a),r*math.sin(a)))
    for n,c,h in (('star','yellow',.12),('star_off','#7f8b93',.05)):
        clear(); poly(pts,0,h,mat(c,.35),.045); shot(f"{out}/{n}.png",1.1,1.1,0,.03,ppc=233,shadow=False); outline(Image.open(f"{out}/{n}.png")).save(f"{out}/{n}.png")
if 'logo' in what:
    clear(); f=bpy.data.fonts.load(font); x=0; word="RECYCLO"; obs=[]
    for i,ch in enumerate(word):
        cu=bpy.data.curves.new(ch,"FONT"); cu.body=ch; cu.font=f; cu.size=1.25; cu.extrude=.13; cu.bevel_depth=.028; cu.bevel_resolution=3
        o=bpy.data.objects.new(ch,cu); bpy.context.collection.objects.link(o); cu.materials.append(mat(["green","blue","amber","red","green","blue","amber"][i],.35)); bpy.context.view_layer.update()
        w=o.dimensions.x; o.location=(x,[.05,-.04,.04,-.05,.03,-.03,.05][i],.15); o.rotation_euler=(0,0,math.radians([4,-4,3,-3,4,-4,3][i])); x+=w+.075; obs.append(o)
    im=shot(f"{out}/logo.png",x+.5,1.9,x/2-.02,.42,ppc=230,shadow=False); outline(im,16,(27,42,46)).save(f"{out}/logo.png")
if 'icon' in what:
    clear(); IT.robot(); r=outline(shot("/tmp/r.png",1.0,1.0,0,.2,ppc=230,shadow=False),7)
    import cairocffi as c; s=c.ImageSurface(c.FORMAT_ARGB32,256,256); g=c.Context(s); R=56
    for (cx,cy,a) in ((R+4,R+4,2),(252-R,R+4,3),(252-R,252-R,0),(R+4,252-R,1)): g.arc(cx,cy,R,a*math.pi/2,(a+1)*math.pi/2)
    g.close_path(); g.set_source_rgb(.12,.55,.47); g.fill(); s.write_to_png("/tmp/bg.png"); b=Image.open("/tmp/bg.png").convert("RGBA"); r=r.resize((226,226),Image.LANCZOS); b.alpha_composite(r,(15,12)); b.save(f"{out}/icon.png")
if 'title' in what:
    clear()
    def put(f,x,y,rz=0,*a): group(new_objs(f,*a),x,y,rz=rz)
    box(0,0,-.2,40,40,.2,mat("#3f8278",.95),0)
    for i in range(-9,14):
        for j in range(-5,13): box(i+.0,j,-.06,.965,.965,.07,mat("#5a978c" if (i+j)%2 else "#54908a",.9),.02)
    # chaîne de production décorative
    def belt(x0,x1,y): put(lambda: M.belt(.3,x0=x0,length=x1-x0),0,y)
    belt(-6,.5,0); put(M.smelter,1,0,0,.25); belt(1.5,3.5,0); put(M.flask_asm,4.5,-.5,0,.1); belt(5.5,10,0)
    belt(-6,2,-3); put(M.robot_asm,3.5,-3.5,0,.4); belt(5,10,-3)
    belt(-6,.5,2.2); put(M.shredder,1,2.2,0,.2); belt(1.5,2.5,2.2); put(M.furnace,3,2.2,0,.2); put(M.sorter,4,2.2,0,.2); belt(4.5,5.9,2.2); put(M.lamp_asm,6.9,2.7,0,.25)
    def it(f,x,y,s=.62,rz=0):
        o=new_objs(f); bpy.context.view_layer.update()
        for q in o: q.matrix_world=Matrix.Translation((x,y,.1))@Matrix.Scale(s,4)@Matrix.Rotation(math.radians(rz),4,"Z")@q.matrix_world
    for x,f in ((-.1,IT.can),(-1.1,IT.can),(-2.1,IT.can)): it(f,x,0)
    for x in (2.1,2.8): it(IT.alu,x,0)
    for x in (6.1,7.1): it(IT.flask,x,0)
    for x in (5.4,6.5,7.6): it(IT.robot,x,-3,.7)
    for x,f in ((1.4,IT.copper),(.4,IT.alu),(-.6,IT.pellets)): it(f,x,-3)
    it(IT.bottle,.1,2.2); it(IT.jar,2.1,2.2); it(IT.glass,5.1,2.2)
    for f,x,y in ((M.plant,2.2,-1.5),(M.barrels,.6,-1.5),(M.cone,6.6,-1.4),(M.crate,7.8,-1.6),(M.bale,3.1,3.6),(M.pallet,5.2,3.8)): put(f,x,y)
    cam=sc.camera; cam.data.type="PERSP"; cam.data.lens=40; cam.location=(1.9,-9.2,8.2); cam.rotation_euler=(math.radians(46),0,math.radians(4)); cam.data.clip_end=100
    sc.render.film_transparent=False; sc.render.resolution_x=1920; sc.render.resolution_y=1080; sc.cycles.samples=40; sc.render.filepath=f"{out}/title.png"; bpy.ops.render.render(write_still=True)
print("DONE title")
