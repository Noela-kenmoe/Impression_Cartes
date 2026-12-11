// fichier CardTemplate.cpp pour tester l'affichage du gabarit sur une illustration
#include "CardTemplate.h"

void PlaceCardTemplate(CardTemplate& tpl, double x_mm, double y_mm) {
    // Pas encore implémenté : ne modifie rien
    (void)tpl ;
    (void)x_mm ;
    (void)y_mm ;
}

RectMm GetTrimRectMm(const CardTemplate& tpl) {
    (void)tpl ;
    return { 0.0, 0.0, 0.0, 0.0 } ; // Valeur fausse volontaire
}

RectMm GetBleedRectMm(const CardTemplate& tpl) {
    (void)tpl ;
    return { 0.0, 0.0, 0.0, 0.0 } ; // Valeur fausse volontaire
}

RectMm GetSafeRectMm(const CardTemplate& tpl) {
    (void)tpl ;
    return { 0.0, 0.0, 0.0, 0.0 } ; // Valeur fausse volontaire
}

double MmToPixels300Dpi(double mm) {
    (void)mm ;
    return 0.0 ; // Valeur fausse volontaire
}
