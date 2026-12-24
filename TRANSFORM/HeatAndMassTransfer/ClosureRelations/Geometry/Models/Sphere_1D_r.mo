within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Sphere_1D_r "Sphere | 1D | Divided in r"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_1D(
      final ns={nR}, final figure=3);
  parameter Integer nR(min=1) = 1 "# of nodes in r-direction";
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
    "Specify angle or dphis in phi-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length drs[nR](each min=0) = fill((r_outer - r_inner)/nR, nR)
    "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nR](each min=0) = fill(angle_theta, nR)
    "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dphis[nR](each min=0) = fill(angle_phi, nR)
    "Unit volume angles of phi-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nR] "Position in r-dimension";
  SI.Angle thetas[nR] "Position in theta-dimension";
  SI.Angle phis[nR] "Position in phi-dimension";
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
    phis[i] = 0.5*dphis[i];
  end for;
  for i in 1:nR loop
    Vs[i] = 1/3*((rs[i] + 0.5*drs[i])^3 - (rs[i] - 0.5*drs[i])^3)*dthetas[i]*(
      -Modelica.Math.cos(phis[i] + 0.5*dphis[i]) + Modelica.Math.cos(phis[i] -
      0.5*dphis[i]));
  end for;
  for i in 1:nR loop
    crossAreas_1[i] = (rs[i] - 0.5*drs[i])^2*dthetas[i]*(-Modelica.Math.cos(
      phis[i] + 0.5*dphis[i]) + Modelica.Math.cos(phis[i] - 0.5*dphis[i]));
  end for;
  crossAreas_1[nR + 1] = (rs[nR] + 0.5*drs[nR])^2*dthetas[nR]*(-
    Modelica.Math.cos(phis[nR] + 0.5*dphis[nR]) + Modelica.Math.cos(phis[nR] -
    0.5*dphis[nR]));
  for i in 1:nR loop
    dlengths_1[i] = drs[i];
  end for;
  for i in 1:nR loop
    cs_1[i] = rs[i]*Modelica.Math.cos(thetas[i])*Modelica.Math.sin(phis[i]);
  end for;
  for i in 1:nR loop
    // Faces at theta = const (dimension 2): half-plane sectors, 1/2*(r_out^2 - r_in^2)*dphi
    if dthetas[i] < 2*Modelica.Constants.pi - 1e-6 then
      surfaceAreas_2a[i] = 0.5*((rs[i] + 0.5*drs[i])^2 - (rs[i] - 0.5*drs[i])^2)*
        dphis[i];
      surfaceAreas_2b[i] = 0.5*((rs[i] + 0.5*drs[i])^2 - (rs[i] - 0.5*drs[i])^2)*
        dphis[i];
    else
      surfaceAreas_2a[i] = 0;
      surfaceAreas_2b[i] = 0;
    end if;
    // Faces at phi = const (dimension 3): cones, 1/2*(r_out^2 - r_in^2)*dtheta*sin(phi),
    // a at the lower and b at the upper phi of the volume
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
<p>Ball or spherical shell, or a part of one, divided into shells along its radius (dimension 1). Heat flows from <code>port_a1</code> at <code>r_inner</code> to <code>port_b1</code> at the outer radius.</p>
<h4>Equations</h4>
<p>For a volume between the radii <code>r_a</code> and <code>r_b</code> and the polar angles <code>phi_a</code> and <code>phi_b</code>, with the angle <code>dtheta</code> around the axis, all exact:</p>
<pre>
V = 1/3*(r_b^3 - r_a^3)*dtheta*(cos(phi_a) - cos(phi_b))
A_r = r^2*dtheta*(cos(phi_a) - cos(phi_b))    at constant r
A_theta = 1/2*(r_b^2 - r_a^2)*dphi            at constant theta
A_phi = 1/2*(r_b^2 - r_a^2)*dtheta*sin(phi)   at constant phi
</pre>
<p>Side 2 is the pair of faces at constant <code>theta</code>, zero for a whole circle. Side 3 is the pair of cones at constant <code>phi</code>, zero from pole to pole.</p>
<h4>Use</h4>
<ul>
<li>In a body without a hole (<code>r_inner</code> = 0) the face at <code>port_a1</code> has no area. Hide the state there (<code>exposeState_a1 = false</code>) and use <code>ParabolicFlux</code>, for trace substances <code>ParabolicFluxMass</code>: it finds the value at the center itself and is exact for steady, uniform heating at constant conductivity. With <code>ForwardDifference_1O</code> or <code>ForwardDifferenceMass_1O</code> expose the state, because otherwise nothing sets the value at the port. That costs accuracy: the innermost volume then has the value of its center.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Sphere_1D_r;
