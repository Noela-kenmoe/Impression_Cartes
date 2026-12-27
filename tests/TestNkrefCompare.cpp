// tests/TestNkrefCompare.cpp
#include <cstdio>
#include <cstdint>
#include <cstdlib>

#include "../src/NkRef/NkRefBoard.h"
#include "../src/NkRef/NkRefView.h"
#include "../src/NkRef/NkRefFile.h"

namespace {

uint32_t ReadU32LE(const uint8_t* p) {
    return static_cast<uint32_t>(p[0])
         | (static_cast<uint32_t>(p[1]) << 8)
         | (static_cast<uint32_t>(p[2]) << 16)
         | (static_cast<uint32_t>(p[3]) << 24) ;
}

int Fail(const char* msg) {
    std::fprintf(stderr, "[ECHEC] %s\n", msg) ;
    return 1 ;
}

} // namespace

int main() {
    const char* fixturePath = "tests/Fixtures/planche_v1_origin.nkref" ;

    FILE* f = std ::fopen(fixturePath, "rb") ;
    if ( !f) {
        return Fail("Impossible d'ouvrir tests/Fixtures/planche_v1_origin.nkref ") ;
    }

    if (std ::fseek(f, 0, SEEK_END) != 0) {
        std ::fclose(f) ;
        return Fail("fseek impossible") ;
    }
    const long fileSize = std ::ftell(f) ;
    if (fileSize < 8) {
        std ::fclose(f) ;
        return Fail("Fichier trop court pour contenir l'en-tete NKRF ") ;
    }
    std ::rewind(f) ;

    uint8_t* data = static_cast<uint8_t*>(std ::malloc(static_cast<size_t>(fileSize))) ;
    if ( !data) {
        std ::fclose(f) ;
        return Fail("Allocation mémoire impossible ") ;
    }

    const size_t readBytes = std ::fread(data, 1, static_cast<size_t>(fileSize), f) ;
    std ::fclose(f) ;
    if (readBytes != static_cast<size_t>(fileSize)) {
        std ::free(data) ;
        return Fail("Lecture incomplete du fichier fixture ") ;
    }

    if (data[0] != 'N' || data[1] != 'K' || data[2] != 'R' || data[3] != 'F') {
        std::free(data) ;
        return Fail("Magic bytes NKRF invalides ") ;
    }

    const uint32_t version = ReadU32LE(data + 4) ;
    if (version < 1) {
        std::free(data) ;
        return Fail("Version NKRF invalide (< 1)") ;
    }

    nkentseu::NkVector<nkref ::NkRefLoadedItem> items ;
    nkentseu::NkVector<nkref ::NkRefStroke> strokes ;
    nkref::NkRefView view ;
    bool showGrid = false ;
    bool out = false ;

    const bool ok = nkref ::NkRefDeserialize(
        data,
        static_cast<nkentseu::usize>(fileSize),
        items,
        strokes,
        view,
        out,
        showGrid
    ) ;
    std::free(data) ;

    if ( !ok) {
        std ::fprintf(stderr, "[ECHEC] NkRefDeserialize a echoue (version=%u)\n ", version) ;
        return 1 ;
    }

    if (view.zoom <= 0.0f) {
        return Fail("view.zoom invalide apres deserialisation ") ;
    }

    if (items.Size() == 0 && strokes.Size() == 0) {
        return Fail("La planche d'origine ne contient ni item ni trait ") ;
    }

    for (nkentseu::usize i = 0 ; i < items.Size() ; ++i) {
        if (items[i].src.Empty()) {
            return Fail("Octets source manquants sur un item embarque ") ;
        }
    }

    std ::printf("[SUCCES] Compatibilite NKRF validee (version=%u, items=%u, traits=%u, grid=%d)\n ",
                version,
                static_cast<unsigned>(items.Size()),
                static_cast<unsigned>(strokes.Size()),
                showGrid ? 1 : 0) ;
    return 0 ;
}


