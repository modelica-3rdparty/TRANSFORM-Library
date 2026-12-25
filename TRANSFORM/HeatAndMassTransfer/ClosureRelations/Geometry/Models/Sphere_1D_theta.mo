within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Sphere_1D_theta "Sphere | 1D | Divided in theta"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_1D(
      final ns={nTheta}, final figure=3);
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
  input SI.Angle angle_phi(
    min=0,
    max=Modelica.Constants.pi) = Modelica.Constants.pi
    "Specify overall angle or dphis in phi-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length drs[nTheta](each min=0) = fill(r_outer - r_inner, nTheta)
    "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nTheta](each min=0) = fill(angle_theta/nTheta, nTheta)
    "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dphis[nTheta](each min=0) = fill(angle_phi, nTheta)
    "Unit volume angles of phi-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nTheta] "Position in r-dimension";
  SI.Angle thetas[nTheta] "Position in theta-dimension";
  SI.Angle phis[nTheta] "Position in phi-dimension";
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
    phis[j] = 0.5*dphis[j];
  end for;
  for j in 1:nTheta loop
    Vs[j] = 1/3*((rs[j] + 0.5*drs[j])^3 - (rs[j] - 0.5*drs[j])^3)*dthetas[j]*(
      -Modelica.Math.cos(phis[j] + 0.5*dphis[j]) + Modelica.Math.cos(phis[j] -
      0.5*dphis[j]));
  end for;
  // Faces at theta = const: half-plane sectors, 1/2*(r_out^2 - r_in^2)*dphi
  for j in 1:nTheta loop
    crossAreas_1[j] = 0.5*((rs[j] + 0.5*drs[j])^2 - (rs[j] - 0.5*drs[j])^2)*
      dphis[j];
  end for;
  crossAreas_1[nTheta + 1] = 0.5*((rs[nTheta] + 0.5*drs[nTheta])^2 - (rs[
    nTheta] - 0.5*drs[nTheta])^2)*dphis[nTheta];
  for j in 1:nTheta loop
    dlengths_1[j] = rs[j]*Modelica.Math.sin(phis[j])*dthetas[j];
  end for;
  for j in 1:nTheta loop
    cs_1[j] = rs[j]*Modelica.Math.sin(thetas[j])*Modelica.Math.sin(phis[j]);
  end for;
  for i in 1:nTheta loop
    // Faces at r = const: r^2*dtheta*(cos(phi_lower) - cos(phi_upper))
    surfaceAreas_2a[i] = (rs[i] - 0.5*drs[i])^2*dthetas[i]*(Modelica.Math.cos(
      phis[i] - 0.5*dphis[i]) - Modelica.Math.cos(phis[i] + 0.5*dphis[i]));
    surfaceAreas_2b[i] = (rs[i] + 0.5*drs[i])^2*dthetas[i]*(Modelica.Math.cos(
      phis[i] - 0.5*dphis[i]) - Modelica.Math.cos(phis[i] + 0.5*dphis[i]));
    // Faces at phi = const: cones, 1/2*(r_out^2 - r_in^2)*dtheta*sin(phi)
    if dphis[i] < Modelica.Constants.pi then
      surfaceAreas_3a[i] = 0.5*((rs[i] + 0.5*drs[i])^2 - (rs[i] - 0.5*drs[i])^2)*
        dthetas[i]*Modelica.Math.sin(phis[i] - 0.5*dphis[i]);
      surfaceAreas_3b[i] = 0.5*((rs[i] + 0.5*drs[i])^2 - (rs[i] - 0.5*drs[i])^2)*
        dthetas[i]*Modelica.Math.sin(phis[i] + 0.5*dphis[i]);
    else
      surfaceAreas_3a[i] = 0;
      surfaceAreas_3b[i] = 0;
    end if;
  end for;
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Spherical shell, or a part of one, divided like the segments of an orange around its axis (dimension 1). The temperature does not change over the radius or from pole to pole.</p>
<h4>Equations</h4>
<p>For a volume between the radii <code>r_a</code> and <code>r_b</code> and the polar angles <code>phi_a</code> and <code>phi_b</code>, with the angle <code>dtheta</code> around the axis, all exact:</p>
<pre>
V = 1/3*(r_b^3 - r_a^3)*dtheta*(cos(phi_a) - cos(phi_b))
A_r = r^2*dtheta*(cos(phi_a) - cos(phi_b))    at constant r
A_theta = 1/2*(r_b^2 - r_a^2)*dphi            at constant theta
A_phi = 1/2*(r_b^2 - r_a^2)*dtheta*sin(phi)   at constant phi
</pre>
<p>Distance between the two faces of a volume (<code>dlengths</code>), along the arc through its middle radius <code>r_m</code> and middle angle <code>phi_m</code>:</p>
<pre>
l_theta = r_m*sin(phi_m)*dtheta
</pre>
<p>Side 2 is the inner surface (<code>surfaceAreas_2a</code>) and the outer surface (<code>surfaceAreas_2b</code>). Side 3 is the pair of cones at constant <code>phi</code>, zero from pole to pole.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The path around the axis is the arc at the middle radius and the middle <code>phi</code> of a volume. It is much shorter near a pole, so a volume that reaches a pole, or from pole to pole, gives only a rough value.</li>
</ul>
<h4>Use</h4>
<ul>
<li>In a whole circle, connect <code>port_a1</code> to <code>port_b1</code>, volume by volume. With these ports open, no heat flows between the last sector and the first.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Sphere_1D_theta;
