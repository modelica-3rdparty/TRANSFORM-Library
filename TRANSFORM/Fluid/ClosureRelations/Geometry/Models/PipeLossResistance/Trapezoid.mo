within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
model Trapezoid "Trapezoid"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 2.6 - Non-circular correction factor for stabilized flow - Trapezoid
  input SI.Length a1=0.01 "Small parallel dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length a2=0.02 "Large parallel dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length h=0.01 "Distance between a1 and a2"
    annotation (Dialog(group="Inputs"));
  input SI.Angle theta1=atan2(2*h, a2 - a1) "Angle formed by a2 and side 1"
    annotation (Dialog(group="Inputs"));
  input SI.Angle theta2=atan2(h, a2 - a1 - h/tan(theta1)) "Angle formed by a2 and side 2"
    annotation (Dialog(group="Inputs"));
  extends PartialGeometry(
    final dimension=4*crossArea/perimeter,
    final crossArea=0.5*h*(a1+a2),
    final perimeter=a1+a2+h*(1/sin(theta1)+1/sin(theta2)));
  Real R_ah=0.5*(a1+a2)/h "Ratio of parallel sides/height";
protected
  // The tables run over the ratio of the short to the long side
  Real data_R[7]={0,0.1,0.2,0.4,0.6,0.8,1.0};
  Real data_lam[size(data_R, 1)]={1.50,1.34,1.20,1.02,0.94,0.90,0.89} "Re < 2000";
  Real data_turb[size(data_R, 1)]={1.10,1.08,1.06,1.04,1.02,1.01,1.0} "Re > 2000";
equation
  assert(abs(a2 - a1 - h/tan(theta1) - h/tan(theta2)) <= 0.02*max(a1, a2), "Trapezoid: the angles theta1 and theta2 do not fit a1, a2 and h, so the perimeter and the hydraulic diameter are wrong. Without angles the two sides slope equally; with theta1 alone theta2 follows.",
    AssertionLevel.warning);
  ks[1] = Math.interpolate_wLimit(
    data_R,
    data_lam,
    min(R_ah, 1/R_ah),
    useBound=true);
  ks[2] = Math.interpolate_wLimit(
    data_R,
    data_turb,
    min(R_ah, 1/R_ah),
    useBound=true);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/Resistences_ Geometry_PipeLoss_Trapezoid.jpg\"/></p>
<p>The factors are those of a rectangle with the mean width <code>0.5*(a1 + a2)</code> and the height <code>h</code>; either may be the longer side. Without given angles the two sides slope equally; with <code>theta1</code> alone <code>theta2</code> follows from the other sizes.</p>
<p>The flatter the sides slope, the more the laminar factor is too high: 13 % for a section about twice as wide as high, half for sides that slope by 11 deg. Give <code>k_lam</code> with <code>Generic</code> there.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/PipeLossResistance/Trapezoid.html\">Section of a pipe with friction only</a> (web page).</p>
</html>"));
end Trapezoid;
