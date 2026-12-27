// Placement des cartes pour l'impression. Contribution Austin, assistance Codex.
#include "NkRef/Austin/PrintSheet.h"

namespace austin {
PrintCard FromTemplate(const CardTemplate &card) {
    // Limite les dimensions avant conversion en entiers.
    if (!(card.trimW_mm > 0 && card.trimW_mm <= 1000 &&
          card.trimH_mm > 0 && card.trimH_mm <= 1000 &&
          card.bleed_mm >= 0 && card.bleed_mm <= 1000)) return {0, 0, 0, 0};
    return {int(card.trimW_mm * 1000 + 0.5), int(card.trimH_mm * 1000 + 0.5),
            int(card.bleed_mm * 1000 + 0.5), card.copies};
}
int PrintSheet::Width() const {
    return format == PaperFormat::A4 ? 210000 : 297000;
}
int PrintSheet::Height() const {
    return format == PaperFormat::A4 ? 297000 : 420000;
}
int PrintSheet::Capacity(const PrintCard &card) const {
    const int w = Width(), h = Height();
    if (margin < 0 || margin > w / 2 || gap < 0 || gap > h ||
        card.width <= 0 || card.height <= 0 || card.bleed < 0 ||
        card.width > w || card.height > h || card.bleed > w / 2) return 0;
    const int fullW = card.width + 2 * card.bleed;
    const int fullH = card.height + 2 * card.bleed;
    const int usableW = w - 2 * margin, usableH = h - 2 * margin;
    if (fullW > usableW || fullH > usableH) return 0;
    const int cols = (usableW + gap) / (fullW + gap);
    const int rows = (usableH + gap) / (fullH + gap);
    return cols * rows;
}
bool PrintSheet::Place(const PrintCard &card, int index, int &page, PrintRect &trim, PrintRect &bleed) const {
    const int capacity = Capacity(card);
    if (capacity <= 0 || index < 0 || index >= card.copies) return false;
    const int fullW = card.width + 2 * card.bleed;
    const int fullH = card.height + 2 * card.bleed;
    const int cols = (Width() - 2 * margin + gap) / (fullW + gap);
    const int slot = index % capacity;
    page = index / capacity;
    bleed = {margin + (slot % cols) * (fullW + gap),
             margin + (slot / cols) * (fullH + gap), fullW, fullH};
    trim = {bleed.x + card.bleed, bleed.y + card.bleed, card.width, card.height};
    return true;
}

void CropMarks(const PrintRect &trim, const PrintRect &bleed, PrintLine (&marks)[8]) {
    constexpr int gap = 500, length = 1500;
    const int left = bleed.x, right = bleed.x + bleed.width;
    const int top = bleed.y, bottom = bleed.y + bleed.height;
    const int x[] = {trim.x, trim.x + trim.width};
    const int y[] = {trim.y, trim.y + trim.height};
    for (int i = 0; i < 2; ++i) {
        marks[i * 2] = {x[i], top - gap - length, x[i], top - gap};
        marks[i * 2 + 1] = {x[i], bottom + gap, x[i], bottom + gap + length};
        marks[4 + i * 2] = {left - gap - length, y[i], left - gap, y[i]};
        marks[5 + i * 2] = {right + gap, y[i], right + gap + length, y[i]};
    }
}}