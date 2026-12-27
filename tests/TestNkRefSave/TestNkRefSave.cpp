#include "../../src/NkRef/NkRefBoard.h"
#include "../../src/NkRef/NkRefView.h"
#include "../../src/NkRef/NkRefFile.h"
#include "../../src/NkRef/CardTemplate.h"
#include "NKCore/Text/NkSortie.h"

namespace {
int Fail(const char* msg) {
    nkentseu::NkPrintfSortie("[ECHEC] %s\n", msg);
    return 1;
}
}
//using namespace nkref;
int main() {
    nkref::NkRefBoard board;
    nkref::NkRefView view;
    view.center = {12.5f, -3.0f};
    view.zoom = 1.5f;
    bool darkTheme = true;
    bool showGrid = true;

    // 1. Preparer une planche 
    board.AddItem({10.0f, 20.0f}, 256, 256, "carte_test.png");
    nkref::NkRefStroke stroke;
    stroke.points.PushBack({0.0f, 0.0f});
    stroke.points.PushBack({40.0f, 25.0f});
    board.strokes.PushBack(stroke);

    
   CardTemplate tpl;
    tpl.trimW_mm = 63.5;
    tpl.trimH_mm = 88.9;
    tpl.bleed_mm = 3.0;
    tpl.safe_mm  = 3.0;
    PlaceCardTemplate(tpl, 100.0, 150.0);


    // 2. Enregistrer (serialiser) 
    nkentseu::NkVector<nkref::NkRefFileImage> image;
       image.Resize(board.items.Size());
    nkentseu::NkVector<nkentseu::uint8> bytes;
    nkref::NkRefSerialize(bytes, board,image.Data(), view,  darkTheme, showGrid);

    // 3. Rouvrir (deserialiser)
    nkentseu::NkVector<nkref::NkRefLoadedItem> loadedItems;
    nkentseu::NkVector<nkref::NkRefStroke> loadedStrokes;
    nkref::NkRefView loadedView;
    bool out= false;
    bool loadedShowGrid = false;

    const bool ok = nkref::NkRefDeserialize(
        bytes.Data(),
        bytes.Size(),
        loadedItems,
        loadedStrokes,
        loadedView,
        out,
        loadedShowGrid
    );

    if (!ok) return Fail("NkRefDeserialize a echoue apres sauvegarde");
    if (loadedItems.Size() != board.items.Size()) return Fail("Nombre d'items different apres reouverture");
    if (loadedStrokes.Size() != board.strokes.Size()) return Fail("Nombre de traits different apres reouverture");
    if (loadedView.zoom != view.zoom) return Fail("view.zoom modifie apres reouverture");
    if (loadedShowGrid != showGrid) return Fail("showGrid modifie apres reouverture");

    nkentseu::NkPrintfSortie("[SUCCES] Test de sauvegarde et reouverture NKRF valide.\n");
    return 0;
}

