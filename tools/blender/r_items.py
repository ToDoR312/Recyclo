import sys; sys.path.insert(0,'.')
from kit import *; import items, cv2, numpy as np
out=sys.argv[1]; os.makedirs(out,exist_ok=True); only=sys.argv[2:]
reset(); studio(48)
for n,f in items.ITEMS.items():
    if only and n not in only: continue
    clear(); f(); p=f"{out}/{n}.png"
    im=np.array(shot(p,1.14,1.14,0,.17,ppc=224.56,shadow=False))
    # Contour sombre : lisibilité des petits objets sur les convoyeurs.
    a=im[...,3]; ys,xs=np.where(a>40); dx=int(128-(xs.min()+xs.max())/2); dy=int(128-(ys.min()+ys.max())/2)
    im=cv2.warpAffine(im,np.float32([[1,0,dx],[0,1,dy]]),(256,256)); a=im[...,3]
    d=cv2.GaussianBlur(cv2.dilate(a,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(15,15))),(3,3),0)
    al=a[...,None]/255.; o=np.zeros_like(im); o[...,:3]=(im[...,:3]*al+np.array([27,36,50])*(1-al)).astype(np.uint8); o[...,3]=d
    Image.fromarray(o).save(p)
