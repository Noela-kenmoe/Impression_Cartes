/*fichier CardTemplate.cpp pour tester l'affichage du gabarit sur une illustration
 - Le test commenté est celui du test qui échoue */
#include "CardTemplate.h"

void PlaceCardTemplate(CardTemplate& tpl, double x_mm, double y_mm) {
    /*
    Pas encore implémenté : ne modifie rien
    (void)tpl ;
    (void)x_mm ;
    (void)y_mm ;
    */ 
   tpl.originX_mm = x_mm;
   tpl.originY_mm = y_mm;

}

RectMm GetTrimRectMm(const CardTemplate& tpl) {
    /*(void)tpl ;
    return { 0.0, 0.0, 0.0, 0.0 } ;*/ // Valeur fausse volontaire
    RectMm rect;
    rect.w = tpl.trimW_mm;
    rect.h = tpl.trimH_mm;
    rect.x = tpl.originX_mm - (rect.w * 0.5);
    rect.y = tpl.originY_mm - (rect.h * 0.5);
    return rect;
}

RectMm GetBleedRectMm(const CardTemplate& tpl) {
    /*(void)tpl ;
    return { 0.0, 0.0, 0.0, 0.0 } ;*/ // Valeur fausse volontaire
    RectMm trim = GetTrimRectMm(tpl);
    RectMm rect;
    rect.x = trim.x - tpl.bleed_mm;
    rect.y = trim.y - tpl.bleed_mm;
    rect.w = trim.w + (2.0 * tpl.bleed_mm);
    rect.h = trim.h + (2.0 * tpl.bleed_mm);
    return rect;
}

RectMm GetSafeRectMm(const CardTemplate& tpl) {
    /*(void)tpl ;
    return { 0.0, 0.0, 0.0, 0.0 } ;*/ // Valeur fausse volontaire
    RectMm trim = GetTrimRectMm(tpl);
    RectMm rect;
    rect.x = trim.x + tpl.safe_mm;
    rect.y = trim.y + tpl.safe_mm;
    rect.w = trim.w - (2.0 * tpl.safe_mm);
    rect.h = trim.h - (2.0 * tpl.safe_mm);
    return rect;
}

double MmToPixels300Dpi(double mm) {
    /*(void)mm ;
    return 0.0 ; */// Valeur fausse volontaire
    return (mm / 25.4) * 300.0;
}