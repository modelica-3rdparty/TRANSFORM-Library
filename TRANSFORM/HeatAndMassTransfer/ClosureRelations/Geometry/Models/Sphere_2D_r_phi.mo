within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Sphere_2D_r_phi "Sphere | 2D | Divided in r and phi"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_2D(
      final ns={nR,nPhi}, final figure=3, final hasPoles_2=true);
  parameter Integer nR(min=1) = 1 "# of nodes in r-direction";
  parameter Integer nPhi(min=1) = 1 "# of nodes in phi-direction";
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
  input SI.Angle angle_phi(
    min=0,
    max=Modelica.Constants.pi) = Modelica.Constants.pi
    "Specify overall angle or dphis in phi-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length drs[nR,nPhi](each min=0) = fill(
    (r_outer - r_inner)/nR,
    nR,
    nPhi) "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nR,nPhi](each min=0) = fill(
    angle_theta,
    nR,
    nPhi) "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dphis[nR,nPhi](each min=0) = fill(
    angle_phi/nPhi,
    nR,
    nPhi) "Unit volume angles of phi-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nR,nPhi] "Position in r-dimension";
  SI.Angle thetas[nR,nPhi] "Position in theta-dimension";
  SI.Angle phis[nR,nPhi] "Position in phi-dimension";
initial equation
  closedDim_1 = fill(false,nPhi);
  // From pole to pole counts as closed: the end volumes get no half length up to a face, since no heat passes a pole.
  for i in 1:nR loop
    if abs(sum(dphis[i, :]) - Modelica.Constants.pi) < 1e-6 then
      closedDim_2[i] = true;
    else
      closedDim_2[i] = false;
    end if;
  end for;
equation
  // Equations, not an algorithm section: a tool must be able to differentiate Vs.
  // With an algorithm section, OpenModelica (and Dymola in some models) could not
  // keep materials.T as the conduction states and ignored Ts_start.
  for k in 1:nPhi loop
    rs[1, k] = r_inner + 0.5*drs[1, k];
    for i in 2:nR loop
      rs[i, k] = r_inner + sum(drs[1:i - 1, k]) + 0.5*drs[i, k];
    end for;
  end for;
  for i in 1:nR loop
    for k in 1:nPhi loop
      thetas[i, k] = 0.5*dthetas[i, k];
    end for;
  end for;
  for i in 1:nR loop
    phis[i, 1] = 0.5*dphis[i, 1];
    for k in 2:nPhi loop
      phis[i, k] = sum(dphis[i, 1:k - 1]) + 0.5*dphis[i, k];
    end for;
  end for;
  for i in 1:nR loop
    for k in 1:nPhi loop
      Vs[i, k] = 1/3*((rs[i, k] + 0.5*drs[i, k])^3 - (rs[i, k] - 0.5*drs[i, k])
        ^3)*dthetas[i, k]*(-Modelica.Math.cos(phis[i, k] + 0.5*dphis[i, k]) +
        Modelica.Math.cos(phis[i, k] - 0.5*dphis[i, k]));
    end for;
  end for;
  for k in 1:nPhi loop
    for i in 1:nR loop
      crossAreas_1[i, k] = (rs[i, k] - 0.5*drs[i, k])^2*dthetas[i, k]*(-
        Modelica.Math.cos(phis[i, k] + 0.5*dphis[i, k]) + Modelica.Math.cos(
        phis[i, k] - 0.5*dphis[i, k]));
    end for;
    crossAreas_1[nR + 1, k] = (rs[nR, k] + 0.5*drs[nR, k])^2*dthetas[nR, k]*(-
      Modelica.Math.cos(phis[nR, k] + 0.5*dphis[nR, k]) + Modelica.Math.cos(
      phis[nR, k] - 0.5*dphis[nR, k]));
  end for;
  for i in 1:nR loop
    for k in 1:nPhi loop
      // Faces at phi = const: cones, 1/2*(r_out^2 - r_in^2)*dtheta*sin(phi) at the face. 1e-12 instead of 0
      // at a pole passes no heat, but gives a port there a temperature
      crossAreas_2[i, k] = 0.5*((rs[i, k] + 0.5*drs[i, k])^2 - (rs[i, k] - 0.5
        *drs[i, k])^2)*dthetas[i, k]*noEvent(max(1e-12, Modelica.Math.sin(phis[
        i, k] - 0.5*dphis[i, k])));
    end for;
    crossAreas_2[i, nPhi + 1] = 0.5*((rs[i, nPhi] + 0.5*drs[i, nPhi])^2 - (rs[
      i, nPhi] - 0.5*drs[i, nPhi])^2)*dthetas[i, nPhi]*(if closedDim_2[i]
       then 1e-12 else noEvent(max(1e-12, Modelica.Math.sin(phis[i, nPhi] + 0.5
      *dphis[i, nPhi]))));
  end for;
  for i in 1:nR loop
    for k in 1:nPhi loop
      dlengths_1[i, k] = drs[i, k];
      dlengths_2[i, k] = rs[i, k]*dphis[i, k];
    end for;
  end for;
  for i in 1:nR loop
    for k in 1:nPhi loop
      cs_1[i, k] = rs[i, k]*Modelica.Math.cos(thetas[i, k])*Modelica.Math.sin(
        phis[i, k]);
      cs_2[i, k] = rs[i, k]*Modelica.Math.cos(phis[i, k]);
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nPhi loop
      // Faces at theta = const: half-plane sectors, 1/2*(r_out^2 - r_in^2)*dphi
      if dthetas[i, j] < 2*Modelica.Constants.pi - 1e-6 then
        surfaceAreas_3a[i, j] = 0.5*((rs[i, j] + 0.5*drs[i, j])^2 - (rs[i, j] -
          0.5*drs[i, j])^2)*dphis[i, j];
        surfaceAreas_3b[i, j] = 0.5*((rs[i, j] + 0.5*drs[i, j])^2 - (rs[i, j] -
          0.5*drs[i, j])^2)*dphis[i, j];
      else
        surfaceAreas_3a[i, j] = 0;
        surfaceAreas_3b[i, j] = 0;
      end if;
    end for;
  end for;
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Ball or spherical shell, or a part of one, divided along its radius (dimension 1) and along the angle <code>phi</code> from its pole (dimension 2). It fits a body whose temperature is the same all around its axis.</p>
<h4>Equations</h4>
<p>For a volume between the radii <code>r_a</code> and <code>r_b</code> and the polar angles <code>phi_a</code> and <code>phi_b</code>, with the angle <code>dtheta</code> around the axis, all exact:</p>
<pre>
V = 1/3*(r_b^3 - r_a^3)*dtheta*(cos(phi_a) - cos(phi_b))
A_r = r^2*dtheta*(cos(phi_a) - cos(phi_b))    at constant r
A_theta = 1/2*(r_b^2 - r_a^2)*dphi            at constant theta
A_phi = 1/2*(r_b^2 - r_a^2)*dtheta*sin(phi)   at constant phi
</pre>
<p>Distance between the two faces of a volume (<code>dlengths</code>), along the arc through its middle radius <code>r_m</code>:</p>
<pre>
l_r = r_b - r_a
l_phi = r_m*dphi
</pre>
<p>Side 3 is the pair of faces at constant <code>theta</code>, zero for a whole circle.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>No heat passes a pole (<code>phi</code> = 0 or 180 degrees), whatever is connected there.</li>
</ul>
<h4>Use</h4>
<ul>
<li>In a body without a hole (<code>r_inner</code> = 0) the face at <code>port_a1</code> has no area. Hide the state there (<code>exposeState_a1 = false</code>) and use <code>ParabolicFlux</code>, for trace substances <code>ParabolicFluxMass</code>: it finds the value at the center itself and is exact for steady, uniform heating at constant conductivity. With <code>ForwardDifference_1O</code> or <code>ForwardDifferenceMass_1O</code> expose the state, because otherwise nothing sets the value at the port. That costs accuracy: the innermost volume then has the value of its center.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Sphere_2D_r_phi;
