within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Cylinder_2D_r_theta "Cylinder | 2D | Divided in r and theta"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_2D(
      final ns={nR,nTheta}, final figure=2);
  parameter Integer nR(min=1) = 1 "# of nodes in r-direction";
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
  input SI.Length drs[nR,nTheta](each min=0) = fill(
    (r_outer - r_inner)/nR,
    nR,
    nTheta) "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nR,nTheta](each min=0) = fill(
    angle_theta/nTheta,
    nR,
    nTheta) "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length dzs[nR,nTheta](each min=0) = fill(
    length_z,
    nR,
    nTheta) "Unit volume lengths of z-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nR,nTheta] "Position in r-dimension";
  SI.Angle thetas[nR,nTheta] "Position in theta-dimension";
  SI.Length zs[nR,nTheta] "Position in z-dimension";
initial equation
  closedDim_1 = fill(false,nTheta);
  for i in 1:nR loop
    if abs(sum(dthetas[i, :]) - 2*Modelica.Constants.pi) < 1e-6 then
      closedDim_2[i] = true;
    else
      closedDim_2[i] = false;
    end if;
  end for;
equation
  // Equations, not an algorithm section: a tool must be able to differentiate Vs.
  // With an algorithm section, OpenModelica (and Dymola in some models) could not
  // keep materials.T as the conduction states and ignored Ts_start.
  for j in 1:nTheta loop
    rs[1, j] = r_inner + 0.5*drs[1, j];
    for i in 2:nR loop
      rs[i, j] = r_inner + sum(drs[1:i - 1, j]) + 0.5*drs[i, j];
    end for;
  end for;
  for i in 1:nR loop
    thetas[i, 1] = 0.5*dthetas[i, 1];
    for j in 2:nTheta loop
      thetas[i, j] = sum(dthetas[i, 1:j - 1]) + 0.5*dthetas[i, j];
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      zs[i, j] = 0.5*dzs[i, j];
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      Vs[i, j] = 0.5*((rs[i, j] + 0.5*drs[i, j])^2 - (rs[i, j] - 0.5*drs[i, j])
        ^2)*dthetas[i, j]*dzs[i, j];
    end for;
  end for;
  for j in 1:nTheta loop
    for i in 1:nR loop
      crossAreas_1[i, j] = (rs[i, j] - 0.5*drs[i, j])*dthetas[i, j]*dzs[i, j];
    end for;
    crossAreas_1[nR + 1, j] = (rs[nR, j] + 0.5*drs[nR, j])*dthetas[nR, j]*dzs[
      nR, j];
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      crossAreas_2[i, j] = drs[i, j]*dzs[i, j];
    end for;
    crossAreas_2[i, nTheta + 1] = drs[i, nTheta]*dzs[i, nTheta];
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      dlengths_1[i, j] = drs[i, j];
      dlengths_2[i, j] = rs[i, j]*dthetas[i, j];
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      cs_1[i, j] = rs[i, j]*Modelica.Math.cos(thetas[i, j]);
      cs_2[i, j] = rs[i, j]*Modelica.Math.sin(thetas[i, j]);
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      // Faces at z = const: annular sectors of this volume, 1/2*(r_out^2 - r_in^2)*dtheta
      surfaceAreas_3a[i, j] = 0.5*((rs[i, j] + 0.5*drs[i, j])^2 - (rs[i, j] -
        0.5*drs[i, j])^2)*dthetas[i, j];
      surfaceAreas_3b[i, j] = 0.5*((rs[i, j] + 0.5*drs[i, j])^2 - (rs[i, j] -
        0.5*drs[i, j])^2)*dthetas[i, j];
    end for;
  end for;
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Solid or hollow cylinder, or a sector of one, divided along its radius (dimension 1) and around its axis (dimension 2). It fits a wall that is heated on one side of its circumference.</p>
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
l_r = r_b - r_a
l_theta = 1/2*(r_a + r_b)*dtheta
</pre>
<p>Side 3 is the pair of end faces at constant z.</p>
<h4>Use</h4>
<ul>
<li>In a whole circle, connect <code>port_a2</code> to <code>port_b2</code>, volume by volume. With these ports open, no heat flows between the last sector and the first.</li>
<li>In a body without a hole (<code>r_inner</code> = 0) the face at <code>port_a1</code> has no area. Hide the state there (<code>exposeState_a1 = false</code>) and use <code>ParabolicFlux</code>, for trace substances <code>ParabolicFluxMass</code>: it finds the value at the axis itself and is exact for steady, uniform heating at constant conductivity. With <code>ForwardDifference_1O</code> or <code>ForwardDifferenceMass_1O</code> expose the state, because otherwise nothing sets the value at the port. That costs accuracy: the innermost volume then has the value of its axis.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Cylinder_2D_r_theta;
