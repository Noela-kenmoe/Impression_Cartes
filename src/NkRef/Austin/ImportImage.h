#pragma once
#include "NkRef/NkRefBoard.h"
#include "NKCanvas/Renderer/Resources/NkTexture.h"

namespace austin {
class ImportHistory {
    using Texture = nkentseu::renderer::NkTexture;
    nkentseu::uint32 id = 0;
    nkentseu::usize index = 0;
    bool undone = false;
    nkref::NkRefItem item;
    Texture *texture = nullptr;
    nkentseu::NkVector<nkentseu::uint8> source;
public:
    void Clear();
    void Record(nkentseu::uint32 itemId);
    void Undo(nkref::NkRefBoard &board, nkentseu::NkVector<Texture *> &textures,
              nkentseu::NkVector<nkentseu::NkVector<nkentseu::uint8>> &sources, bool &dirty);
    void Redo(nkref::NkRefBoard &board, nkentseu::NkVector<Texture *> &textures,
              nkentseu::NkVector<nkentseu::NkVector<nkentseu::uint8>> &sources, bool &dirty);
};
}
