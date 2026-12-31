within TRANSFORM.Types;
type FreeConvectionSurface = enumeration(
    Vertical "Vertical plate or tall cylinder: dimension is the height",
    HorizontalFacingUp "Horizontal with the fluid above: dimension is area over perimeter",
    HorizontalFacingDown "Horizontal with the fluid below: dimension is area over perimeter",
    HorizontalCylinder "Horizontal cylinder: dimension is the diameter",
    Sphere "Sphere: dimension is the diameter")
  "Enumeration of the surfaces with a correlation for free convection";
