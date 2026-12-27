/*fichier de test qui va :
- Enregistrer la position ou l'artiste pose le centre du gabarit sur l'illustration
- Calculer le rectangle exact de la carte une fois coupée pour tracer la ligne de
 coupe principale sur l'aperçu a caler les traits de coupe
 - Agrandir le rectangle de coupe de chaque coté en latgeur et en hauteur
 -Définir la zone de sécurité
 - Passer les millimètres aux pixels pour dimensionner l'image finale .png à exporter et 
 convertir chaque zone en pixels réels pour l'impression
 */
#include <stdio.h>
#include "NkRef/CardTemplate.h"

static bool ApproxEqual(double a, double b, double eps = 0.0001) {
    double diff = a - b ;
    if (diff < 0.0) {
        diff = -diff ;
    }
    return diff <= eps ;
}

static int TestCardTemplateZonesAndDpi() {
    CardTemplate tpl ;
    tpl.trimW_mm = 63.5 ;
    tpl.trimH_mm = 88.9 ;
    tpl.bleed_mm = 3.0 ;
    tpl.safe_mm  = 3.0 ;

    // 1. Poser le gabarit aux coordonnées (100.0 mm, 150.0 mm)
    PlaceCardTemplate(tpl, 100.0, 150.0) ;
    if ( !ApproxEqual(tpl.originX_mm, 100.0) || !ApproxEqual(tpl.originY_mm, 150.0)) {
        printf("[ECHEC] PlaceCardTemplate : position attendue (100.0, 150.0), obtenue (%.2f, %.2f)\n",
               tpl.originX_mm, tpl.originY_mm) ;
        return 1 ;
    }

    // 2. Vérifier la taille finale (Trim) : 63.5 x 88.9 mm
    RectMm trim = GetTrimRectMm(tpl) ;
    if ( !ApproxEqual(trim.w, 63.5) || !ApproxEqual(trim.h, 88.9)) {
        printf("[ECHEC] GetTrimRectMm : taille attendue (63.5 x 88.9), obtenue (%.2f x %.2f)\n",
               trim.w, trim.h) ;
        return 1 ;
    }

    // 3. Vérifier le fond perdu (Bleed) : +3 mm de chaque côté -> 69.5 x 94.9 mm
    RectMm bleed = GetBleedRectMm(tpl) ;
    if ( !ApproxEqual(bleed.w, 69.5) || !ApproxEqual(bleed.h, 94.9)) {
        printf("[ECHEC] GetBleedRectMm : taille attendue (69.5 x 94.9), obtenue (%.2f x %.2f)\n ",
               bleed.w, bleed.h) ;
        return 1 ;
    }

    // 4. Vérifier la zone de sécurité (Safe) : -3 mm de chaque côté -> 57.5 x 82.9 mm
    RectMm safe = GetSafeRectMm(tpl) ;
    if ( !ApproxEqual(safe.w, 57.5) || !ApproxEqual(safe.h, 82.9)) {
        printf("[ECHEC] GetSafeRectMm : taille attendue (57.5 x 82.9), obtenue (%.2f x %.2f)\n",
               safe.w, safe.h) ;
        return 1 ;
    }

    // 5. Vérifier l’imbrication : Safe à l’intérieur de Trim, Trim à l’intérieur de Bleed
    if ( !(bleed.x < trim.x && trim.x < safe.x && bleed.y < trim.y && trim.y < safe.y)) {
        printf("[ECHEC] Imbrication des zones invalide\n") ;
        return 1 ;
    }

    // 6. Vérifier la conversion millimètres -> pixels à 300 DPI (25.4 mm = 300 px)
    double px = MmToPixels300Dpi(25.4) ;
    if ( !ApproxEqual(px, 300.0)) {
        printf("[ECHEC] MmToPixels300Dpi(25.4) : attendu 300.0, obtenu %.2f\n ", px) ;
        return 1 ;
    }

    printf("[SUCCES] Tous les tests du gabarit de carte sont passes !\n ") ;
    return 0 ;
}

int main() {
    return TestCardTemplateZonesAndDpi() ;
}
