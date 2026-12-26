within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
model Annulus "Annulus | Concentric or eccentric"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 2.7 - Circular correction factor for stabilized flow - Concentric Annulus
  input SI.Length d0=0.01 "Small diameter"
    annotation (Dialog(group="Inputs"));
  input SI.Length d1=0.02 "Large diameter"
    annotation (Dialog(group="Inputs"));
  parameter Boolean use_e_abs=true
    "= true to use e_abs, false e_rel";
  input SI.Length e_abs=0.0 "Absolute off-center distance"
    annotation (Dialog(group="Inputs", enable=use_e_abs));
  input SItf.NonDim e_rel(
    min=0.0,
    max=1.0) = 0.0 "Relative off-center distance, min = 0; max = 1.0"
    annotation (Dialog(group="Inputs", enable=not use_e_abs));
  extends PartialGeometry(
    final dimension=4*crossArea/perimeter,
    final crossArea=0.25*Modelica.Constants.pi*(d1^2 - d0^2),
    final perimeter=Modelica.Constants.pi*(d1 + d0));
  SItf.NonDim e_bar=abs(if use_e_abs then 2*e_abs/(d1 - d0) else e_rel) "Relative off-center distance";
  Real R_d0d1=d0/d1 "Ratio of small/large (d0/d1) diameters";
protected
  Real data_R[11]={0,0.1,0.2,0.3,0.4,0.5,0.6,0.7,0.8,0.9,1.0};
  Real data_B[size(data_R, 1)]={0,0.65,0.90,1.10,1.22,1.30,1.39,1.43,1.45,1.47,1.48};
  Real B=Math.interpolate_wLimit(
      data_R,
      data_B,
      R_d0d1,
      useBound=true);
  Real CF_e_lam=1/(1 + B*e_bar^2) "Laminar eccentricity correction factor";
  Real CF_e_turb=1 - 0.9*(1 - 2/3*e_bar)*e_bar^2
    "Turbulent eccentricity correction factor";
equation
  assert(d0 >= 0 and d0 < d1, "Annulus: d0 is the diameter of the inner tube and must be smaller than d1, that of the outer one, and not negative");
  assert(e_bar <= 1 + 1e-6, "Annulus: the inner tube cuts through the outer one. The off-center distance e_abs must not be larger than (d1 - d0)/2, e_rel not larger than 1");
  // Exact for developed laminar flow between concentric tubes; 1 and 1.5 are its limits.
  // Shah and London, Laminar flow forced convection heat transfer and flow friction in
  // straight and curved ducts, 1971, Eq. 187
  ks[1] = CF_e_lam*noEvent(if R_d0d1 <= 0 then 1 elseif R_d0d1 > 0.9999 then 1.5 else
    (1 - R_d0d1)^2/(1 + R_d0d1^2 + (1 - R_d0d1^2)/log(R_d0d1)));
  // Turbulent factor is taken from a regression of the average of Reynolds
  // values as a function of diameter ratios provided in the source table due to
  // the explicit equation depending on the friction factor which is a
  // difficult calculation and adds unnecessary computational burden.
  // This assumption is valid as the differences are small over large Re ranges.
  ks[2] = CF_e_turb*(1.065943 - 0.057142*(R_d0d1 - 1.0)^2);
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/Resistences_ Geometry_PipeLoss_Annulus.jpg\"/></p><p>The flow area is <code>0.25*pi*(d1^2 - d0^2)</code>; the figure leaves out the factor 0.25.</p>
<p>Gap between two round walls, whose centers may lie apart by <code>e_abs</code>, or by the share <code>e_rel</code> of the mean gap: 0 for an even gap, 1 where the walls touch.</p>
<p>The turbulent correction for an inner tube off center does not depend on <code>d0/d1</code>. For a very thin inner tube, which hardly acts, it is too low by up to 30 %.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/PipeLossResistance/Annulus.html\">Section of a pipe with friction only</a> (web page).</p>
</html>"));
end Annulus;
