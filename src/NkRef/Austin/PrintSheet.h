#pragma once

#include "NkRef/CardTemplate.h"

namespace austin {
// Dimensions en micromètres. L'origine est le coin supérieur gauche de la feuille.
struct PrintRect {
    int x, y, width, height;
};
struct PrintLine {
    int x1, y1, x2, y2;
};
// Huit repères à l'extérieur du fond perdu, alignés sur le format fini.
void CropMarks(const PrintRect &trim, const PrintRect &bleed, PrintLine (&marks)[8]);
struct PrintCard {
    int width = 63500;
    int height = 88900;
    int bleed = 3000;
    int copies = 1;
};
PrintCard FromTemplate(const CardTemplate &card);
enum class PaperFormat { A4, A3 };
struct PrintSheet {
    PaperFormat format = PaperFormat::A4;
    int margin = 5000;
    int gap = 4000;
    int Width() const;
    int Height() const;
    int Capacity(const PrintCard &card) const;
    // index est le numéro de l'exemplaire sur l'ensemble des feuilles.
    // Renvoie false si la carte ou l'index ne peut pas être placé.
    bool Place(const PrintCard &card, int index, int &page, PrintRect &trim, PrintRect &bleed) const;
};
}