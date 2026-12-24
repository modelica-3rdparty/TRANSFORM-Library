within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Cylinder_1D_r "Cylinder | 1D | Divided in r"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_1D(
      final ns={nR}, final figure=2);
  parameter Integer nR(min=1) = 1 "# of nodes in r-direction";
  input SI.Length r_inner=0
    "Inner radius"
    annotation (Dialog(group="Inputs"));
  input SI.Length r_outer=1 "Specify outer radius or drs in r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle angle_theta(
    min=0,
    max=2*Modelica.Constants.pi) = 2*Modelica.Constants.pi
    "Specify angle or dthetas in theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length length_z=1 "Specify length or dzs in z-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length drs[nR](each min=0) = fill((r_outer - r_inner)/nR, nR)
    "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nR](each min=0) = fill(angle_theta, nR)
    "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length dzs[nR](each min=0) = fill(length_z, nR)
    "Unit volume lengths of z-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nR] "Position in r-dimension";
  SI.Angle thetas[nR] "Position in theta-dimension";
  SI.Length zs[nR] "Position in z-dimension";
initial equation
  closedDim_1 = false;
equation
  // Equations, not an algorithm section: a tool must be able to differentiate Vs.
  // With an algorithm section, OpenModelica (and Dymola in some models) could not
  // keep materials.T as the conduction states and ignored Ts_start.
  rs[1] = r_inner + 0.5*drs[1];
  for i in 2:nR loop
    rs[i] = r_inner + sum(drs[1:i - 1]) + 0.5*drs[i];
  end for;
  for i in 1:nR loop
    thetas[i] = 0.5*dthetas[i];
  end for;
  for i in 1:nR loop
    zs[i] = 0.5*dzs[i];
  end for;
  for i in 1:nR loop
    Vs[i] = 0.5*((rs[i] + 0.5*drs[i])^2 - (rs[i] - 0.5*drs[i])^2)*dthetas[i]*
      dzs[i];
  end for;
  for i in 1:nR loop
    crossAreas_1[i] = (rs[i] - 0.5*drs[i])*dthetas[i]*dzs[i];
  end for;
  crossAreas_1[nR + 1] = (rs[nR] + 0.5*drs[nR])*dthetas[nR]*dzs[nR];
  for i in 1:nR loop
    dlengths_1[i] = drs[i];
  end for;
  for i in 1:nR loop
    cs_1[i] = rs[i]*Modelica.Math.cos(thetas[i]);
  end for;
  for i in 1:nR loop
    if dthetas[i] < 2*Modelica.Constants.pi - 1e-6 then
      surfaceAreas_2a[i] = drs[i]*dzs[i];
      surfaceAreas_2b[i] = drs[i]*dzs[i];
    else
      surfaceAreas_2a[i] = 0;
      surfaceAreas_2b[i] = 0;
    end if;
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
<p>Solid or hollow cylinder, or a sector of one, divided into rings along its radius (dimension 1). Heat flows from <code>port_a1</code> at <code>r_inner</code> to <code>port_b1</code> at the outer radius.</p>
<h4>Equations</h4>
<p>For a volume between the radii <code>r_a</code> and <code>r_b</code>, with the angle <code>dtheta</code> and the length <code>dz</code>, all exact:</p>
<pre>
V = 1/2*(r_b^2 - r_a^2)*dtheta*dz
A_r = r*dtheta*dz                             at constant r
A_theta = (r_b - r_a)*dz                      at constant theta
A_z = 1/2*(r_b^2 - r_a^2)*dtheta              at constant z
</pre>
<p>Side 2 is the pair of faces at constant <code>theta</code>, zero for a whole circle. Side 3 is the pair of end faces at constant z.</p>
<h4>Use</h4>
<ul>
<li>In a body without a hole (<code>r_inner</code> = 0) the face at <code>port_a1</code> has no area. Hide the state there (<code>exposeState_a1 = false</code>) and use <code>ParabolicFlux</code>, for trace substances <code>ParabolicFluxMass</code>: it finds the value at the axis itself and is exact for steady, uniform heating at constant conductivity. With <code>ForwardDifference_1O</code> or <code>ForwardDifferenceMass_1O</code> expose the state, because otherwise nothing sets the value at the port. That costs accuracy: the innermost volume then has the value of its axis.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Cylinder_1D_r;
