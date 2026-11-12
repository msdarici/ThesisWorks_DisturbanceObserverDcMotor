import pypdfium2 as pdfium
from PIL import Image, ImageOps, ImageDraw
from pathlib import Path
root=Path("C:/git/ThesisWorks_DisturbanceObserverDcMotor/report")
doc=pdfium.PdfDocument(str(root/"main.pdf"))
thumbs=[]
for i,page in enumerate(doc):
    im=page.render(scale=1.15).to_pil().convert("RGB")
    im.save(root/"work"/f"page-{i+1}.png")
    im.thumbnail((350,500))
    tile=Image.new("RGB",(370,530),"#dce2e5")
    tile.paste(im,((370-im.width)//2,20))
    ImageDraw.Draw(tile).text((10,510),f"Page {i+1}",fill="black")
    thumbs.append(tile)
sheet=Image.new("RGB",(370*4,530*((len(thumbs)+3)//4)),"#dce2e5")
for i,im in enumerate(thumbs):sheet.paste(im,((i%4)*370,(i//4)*530))
sheet.save(root/"work"/"overview.png")
print("Pages:",len(doc))

