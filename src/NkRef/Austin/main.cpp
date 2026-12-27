// Ajout du sélecteur et historique du dernier import, extrait de main.cpp.
// Contribution préparée avec Codex, voir CREDITS.md.
#include "NkRef/Austin/ImportImage.h"
#include "NKMemory/NkUniquePtr.h"
#include "NKCore/NkTraits.h"
#include "NKCore/Text/NkSortie.h"

using namespace nkentseu;

namespace austin {
void ImportHistory::Clear() {
    if (texture) memory::NkGetDefaultAllocator().Delete(texture);
    texture = nullptr;
    source.Clear();
    id = 0;
    undone = false;
}
void ImportHistory::Record(uint32 itemId) {
    Clear();
    id = itemId;
}
void ImportHistory::Undo(nkref::NkRefBoard &board, NkVector<Texture *> &textures,
                         NkVector<NkVector<uint8>> &sources, bool &dirty) {
    if (!id || undone) return;
    for (usize i = 0; i < board.items.Size(); ++i) {
        if (board.items[i].id != id) continue;
        index = i;
        item = board.items[i];
        item.selected = false;
        texture = textures[i];
        source = traits::NkMove(sources[i]);
        board.items.RemoveAt(i);
        textures.RemoveAt(i);
        sources.RemoveAt(i);
        board.active = -1;
        dirty = true;
        undone = true;
        NkPrintfSortie("[NkRef] import annule\n");
        return;
    }
    Clear();
}
void ImportHistory::Redo(nkref::NkRefBoard &board, NkVector<Texture *> &textures,
                         NkVector<NkVector<uint8>> &sources, bool &dirty) {
    if (!id || !undone || !texture) return;
    board.items.PushBack(item);
    textures.PushBack(texture);
    sources.PushBack(traits::NkMove(source));
    for (usize i = board.items.Size() - 1; i > index; --i) {
        nkref::NkRefItem tmp = board.items[i - 1];
        board.items[i - 1] = board.items[i];
        board.items[i] = tmp;
        Texture *t = textures[i - 1];
        textures[i - 1] = textures[i];
        textures[i] = t;
        NkVector<uint8> bytes = traits::NkMove(sources[i - 1]);
        sources[i - 1] = traits::NkMove(sources[i]);
        sources[i] = traits::NkMove(bytes);
    }
    texture = nullptr;
    undone = false;
    dirty = true;
    NkPrintfSortie("[NkRef] import retabli\n");
}
}
