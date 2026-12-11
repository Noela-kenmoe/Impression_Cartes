#pragma once

struct RectMm {
    double x ;
    double y ;
    double w ;
    double h ;
} ;

struct CardTemplate {
    double originX_mm = 0.0 ;
    double originY_mm = 0.0 ;
    double trimW_mm   = 63.5 ;
    double trimH_mm   = 88.9 ;
    double bleed_mm   = 3.0 ;
    double safe_mm    = 3.0 ;
    int    copies     = 1 ;
} ;

void   PlaceCardTemplate(CardTemplate& tpl, double x_mm, double y_mm) ;
RectMm GetTrimRectMm(const CardTemplate& tpl) ;
RectMm GetBleedRectMm(const CardTemplate& tpl) ;
RectMm GetSafeRectMm(const CardTemplate& tpl) ;
double MmToPixels300Dpi(double mm) ;
