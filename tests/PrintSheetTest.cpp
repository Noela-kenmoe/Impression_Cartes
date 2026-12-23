#include "NkRef/Austin/PrintSheet.h"

int main() {
    austin::PrintSheet sheet;
    CardTemplate templateCard;
    templateCard.copies = 13;
    austin::PrintCard card = austin::FromTemplate(templateCard);
    if (card.width != 63500 || card.height != 88900 || card.copies != 13) return 10;
    templateCard.trimW_mm = -1;
    if (sheet.Capacity(austin::FromTemplate(templateCard)) != 0) return 11;
    card.copies = 13;
    if (sheet.Width() != 210000 || sheet.Height() != 297000 || sheet.Capacity(card) != 4) return 1;
    int page = -1;
    austin::PrintRect trim{}, bleed{};
    if (!sheet.Place(card, 4, page, trim, bleed) || page != 1) return 2;
    if (trim.x != bleed.x + 3000 || trim.y != bleed.y + 3000 ||
        trim.width != 63500 || trim.height != 88900) return 3;
    austin::PrintLine marks[8]{};
    austin::CropMarks(trim, bleed, marks);
    if (marks[0].x1 != trim.x || marks[0].x2 != trim.x ||
        marks[0].y2 >= bleed.y || marks[4].y1 != trim.y ||
        marks[4].x2 >= bleed.x) return 4;
    if (sheet.Place(card, -1, page, trim, bleed) || sheet.Place(card, 13, page, trim, bleed)) return 5;
    sheet.format = austin::PaperFormat::A3;
    if (sheet.Width() != 297000 || sheet.Height() != 420000 || sheet.Capacity(card) != 12) return 6;
    if (!sheet.Place(card, 12, page, trim, bleed) || page != 1) return 7;
    card.width = 400000;
    if (sheet.Capacity(card) != 0 || sheet.Place(card, 0, page, trim, bleed)) return 8;
    card.width = 0;
    if (sheet.Capacity(card) != 0) return 9;
    return 0;
}