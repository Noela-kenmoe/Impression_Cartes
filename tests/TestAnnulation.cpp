#include <cstdio>
#include "src/NkRef/NkRefBoard.h"

namespace {
int Fail(const char* msg) {
    std::fprintf(stderr, "[ECHEC] %s\n", msg);
    return 1;
}
}

int main() {
    nkref::NkRefBoard board;

    // Etat A : aucun trait
    board.UndoStroke();
    if (!board.strokes.Empty()) {
        return Fail("UndoStroke sur planche vide ne doit pas ajouter/corrompre de trait");
    }

    nkref::NkRefStroke s1;
    board.strokes.PushBack(s1);
    for (int i = 0; i < 5; ++i) {
        board.AppendStrokePoint({i * 10.0f, i * 5.0f}, 1.0f);
    }
    if (board.strokes.Size() != 1 || board.strokes[0].points.Size() != 5) {
        return Fail("Le trait multi-points n'a pas ete enregistre correctement");
    }
    board.UndoStroke();
    if (!board.strokes.Empty()) {
        return Fail("UndoStroke n'a pas annule l'ensemble du geste multi-evenements");
    }

    nkref::NkRefStroke g1;
    board.strokes.PushBack(g1);
    board.AppendStrokePoint({10.0f, 10.0f}, 1.0f);
    board.AppendStrokePoint({20.0f, 15.0f}, 1.0f);

    nkref::NkRefStroke g2;
    board.strokes.PushBack(g2);
    board.AppendStrokePoint({50.0f, 50.0f}, 1.0f);
    board.AppendStrokePoint({60.0f, 55.0f}, 1.0f);

    if (board.strokes.Size() != 2) {
        return Fail("Deux gestes auraient du produire 2 traits");
    }
    board.UndoStroke();
    if (board.strokes.Size() != 1) {
        return Fail("Apres le 1er UndoStroke, il doit rester 1 trait (g1)");
    }
    board.UndoStroke();
    if (!board.strokes.Empty()) {
        return Fail("Apres le 2e UndoStroke, la planche doit etre vide");
    }

    std::printf("[SUCCES] Tests UndoStroke valides (multi-evenements + 2 gestes successifs).\n");
    return 0;
}








