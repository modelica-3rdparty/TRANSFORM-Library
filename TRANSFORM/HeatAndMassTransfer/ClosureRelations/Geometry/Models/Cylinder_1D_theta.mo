within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Cylinder_1D_theta "Cylinder | 1D | Divided in theta"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_1D(
      final ns={nTheta}, final figure=2);
  parameter Integer nTheta(min=1) = 1 "# of nodes in theta-direction";
  input SI.Length r_inner=0
    "Inner radius"
    annotation (Dialog(group="Inputs"));
  input SI.Length r_outer=1 "Specify outer radius or drs in r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle angle_theta(
    min=0,
    max=2*Modelica.Constants.pi) = 2*Modelica.Constants.pi
    "Specify overall angle or dthetas in theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length length_z=1 "Specify length or dzs in z-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length drs[nTheta](each min=0) = fill(r_outer - r_inner, nTheta)
    "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nTheta](each min=0) = fill(angle_theta/nTheta, nTheta)
    "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length dzs[nTheta](each min=0) = fill(length_z, nTheta)
    "Unit volume lengths of z-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nTheta] "Position in r-dimension";
  SI.Angle thetas[nTheta] "Position in theta-dimension";
  SI.Length zs[nTheta] "Position in z-dimension";
initial equation
  if abs(sum(dthetas) - 2*Modelica.Constants.pi) < 1e-6 then
    closedDim_1 = true;
  else
    closedDim_1 = false;
  end if;
equation
  // Equations, not an algorithm section: a tool must be able to differentiate Vs.
  // With an algorithm section, OpenModelica (and Dymola in some models) could not
  // keep materials.T as the conduction states and ignored Ts_start.
  for j in 1:nTheta loop
    rs[j] = r_inner + 0.5*drs[j];
  end for;
  thetas[1] = 0.5*dthetas[1];
  for j in 2:nTheta loop
    thetas[j] = sum(dthetas[1:j - 1]) + 0.5*dthetas[j];
  end for;
  for j in 1:nTheta loop
    zs[j] = 0.5*dzs[j];
  end for;
  for j in 1:nTheta loop
    Vs[j] = 0.5*((rs[j] + 0.5*drs[j])^2 - (rs[j] - 0.5*drs[j])^2)*dthetas[j]*
      dzs[j];
  end for;
  for j in 1:nTheta loop
    crossAreas_1[j] = drs[j]*dzs[j];
  end for;
  crossAreas_1[nTheta + 1] = drs[nTheta]*dzs[nTheta];
  for j in 1:nTheta loop
    dlengths_1[j] = rs[j]*dthetas[j];
  end for;
  for j in 1:nTheta loop
    cs_1[j] = rs[j]*Modelica.Math.sin(thetas[j]);
  end for;
  for i in 1:nTheta loop
    surfaceAreas_2a[i] = r_inner*dthetas[i]*dzs[i];
    surfaceAreas_2b[i] = (r_inner + drs[i])*dthetas[i]*dzs[i];
    // Faces at z = const: annular sectors of this volume, 1/2*(r_out^2 - r_in^2)*dtheta
    surfaceAreas_3a[i] = 0.5*((rs[i] + 0.5*drs[i])^2 - (rs[i] - 0.5*drs[i])^2)*
      dthetas[i];
    surfaceAreas_3b[i] = 0.5*((rs[i] + 0.5*drs[i])^2 - (rs[i] - 0.5*drs[i])^2)*
      dthetas[i];
  end for;
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Wall of a cylinder divided around its axis (dimension 1), as a full ring or an arc, with one volume over the radius and one along the axis.</p>
<h4>Equations</h4>
<p>For a volume between the radii <code>r_a</code> and <code>r_b</code>, with the angle <code>dtheta</code> and the length <code>dz</code>, all exact:</p>
<pre>
V = 1/2*(r_b^2 - r_a^2)*dtheta*dz
A_r = r*dtheta*dz                             at constant r
A_theta = (r_b - r_a)*dz                      at constant theta
A_z = 1/2*(r_b^2 - r_a^2)*dtheta              at constant z
</pre>
<p>Distance between the two faces of a volume (<code>dlengths</code>), along the arc at its middle radius:</p>
<pre>
l_theta = 1/2*(r_a + r_b)*dtheta
</pre>
<p>Side 2 is the inner surface (<code>surfaceAreas_2a</code>) and the outer surface (<code>surfaceAreas_2b</code>). Side 3 is the pair of end faces at constant z.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The path around the axis is the arc at the middle radius. In a thick ring the inner part conducts better than that: use <code>Cylinder_2D_r_theta</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li>In a full ring, connect <code>port_a1</code> and <code>port_b1</code> of the conduction model to each other. With both ports open, no heat flows between the last node and the first.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Cylinder_1D_theta;
