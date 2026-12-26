within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
model CircleSector "Circle sector"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 2.8 - Circular correction factor for stabilized flow - Triangular
  // The three triangles have been condensed to 1 implementation due to the
  // relatively small variation between the three
  input SI.Length r0=0.01 "Sector radius"
    annotation (Dialog(group="Inputs"));
  input SI.Angle theta=Modelica.Units.Conversions.from_deg(  30) "Sector angle"
    annotation (Dialog(group="Inputs"));
  extends PartialGeometry(
    final dimension=4*crossArea/perimeter,
    final crossArea=0.5*r0*r0*theta,
    final perimeter=2*r0 + r0*theta);
    SI.Angle beta = 0.5*theta "Sector half-angle";
protected
   Real data_deg[8]=Modelica.Units.Conversions.from_deg(  {0,10,20,30,40,60,80,90});
   Real data_lam[size(data_deg, 1)]={0.75,0.82,0.86,0.89,0.92,0.95,0.98,1.0} "Re < 2000";
   Real data_turb[size(data_deg, 1)]={0.75,0.84,0.89,0.93,0.96,0.98,0.99,1.0};
equation
  ks[1] = Math.interpolate_wLimit(
     data_deg,
     data_lam,
     beta,
     useBound=true);
  ks[2] = Math.interpolate_wLimit(
     data_deg,
     data_turb,
     beta,
     useBound=true);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pipe whose section is a sector of a circle. The factors on the friction factor of a round pipe with the same hydraulic diameter are interpolated in a table over the half-angle <code>beta</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The table ends at <code>beta</code> = 90 deg, a half circle. A larger sector takes the factors of the half circle.</li>
</ul>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/Resistences_ Geometry_PipeLoss_CircleSector.jpg\"/></p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/PipeLossResistance/CircleSector.html\">Section of a pipe with friction only</a> (web page).</p>
</html>"));
end CircleSector;
