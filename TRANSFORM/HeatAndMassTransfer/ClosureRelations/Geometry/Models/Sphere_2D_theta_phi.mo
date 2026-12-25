within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Sphere_2D_theta_phi "Sphere | 2D | Divided in theta and phi"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_2D(
      final ns={nTheta,nPhi}, final figure=3, final hasPoles_2=true);
  parameter Integer nTheta(min=1) = 1 "# of nodes in theta-direction";
  parameter Integer nPhi(min=1) = 1 "# of nodes in phi-direction";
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
  input SI.Length drs[nTheta,nPhi](each min=0) = fill(
    r_outer - r_inner,
    nTheta,
    nPhi) "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nTheta,nPhi](each min=0) = fill(
    angle_theta/nTheta,
    nTheta,
    nPhi) "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dphis[nTheta,nPhi](each min=0) = fill(
    angle_phi/nPhi,
    nTheta,
    nPhi) "Unit volume angles of phi-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nTheta,nPhi] "Position in r-dimension";
  SI.Angle thetas[nTheta,nPhi] "Position in theta-dimension";
  SI.Angle phis[nTheta,nPhi] "Position in phi-dimension";
initial equation
  for i in 1:nPhi loop
    if abs(sum(dthetas[:, i]) - 2*Modelica.Constants.pi) < 1e-6 then
      closedDim_1[i] = true;
    else
      closedDim_1[i] = false;
    end if;
  end for;
  // From pole to pole counts as closed: the end volumes get no half length up to a face, since no heat passes a pole.
  for i in 1:nTheta loop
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
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      rs[j, k] = r_inner + 0.5*drs[j, k];
    end for;
  end for;
  for k in 1:nPhi loop
    thetas[1, k] = 0.5*dthetas[1, k];
    for j in 2:nTheta loop
      thetas[j, k] = sum(dthetas[1:j - 1, k]) + 0.5*dthetas[j, k];
    end for;
  end for;
  for j in 1:nTheta loop
    phis[j, 1] = 0.5*dphis[j, 1];
    for k in 2:nPhi loop
      phis[j, k] = sum(dphis[j, 1:k - 1]) + 0.5*dphis[j, k];
    end for;
  end for;
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      Vs[j, k] = 1/3*((rs[j, k] + 0.5*drs[j, k])^3 - (rs[j, k] - 0.5*drs[j, k])
        ^3)*dthetas[j, k]*(-Modelica.Math.cos(phis[j, k] + 0.5*dphis[j, k]) +
        Modelica.Math.cos(phis[j, k] - 0.5*dphis[j, k]));
    end for;
  end for;
  for k in 1:nPhi loop
    for j in 1:nTheta loop
      // Faces at theta = const: half-plane sectors, 1/2*(r_out^2 - r_in^2)*dphi
      crossAreas_1[j, k] = 0.5*((rs[j, k] + 0.5*drs[j, k])^2 - (rs[j, k] - 0.5
        *drs[j, k])^2)*dphis[j, k];
    end for;
    crossAreas_1[nTheta + 1, k] = 0.5*((rs[nTheta, k] + 0.5*drs[nTheta, k])^2
       - (rs[nTheta, k] - 0.5*drs[nTheta, k])^2)*dphis[nTheta, k];
  end for;
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      // Faces at phi = const: cones, 1/2*(r_out^2 - r_in^2)*dtheta*sin(phi) at the face. 1e-12 instead of 0
      // at a pole passes no heat, but gives a port there a temperature
      crossAreas_2[j, k] = 0.5*((rs[j, k] + 0.5*drs[j, k])^2 - (rs[j, k] - 0.5
        *drs[j, k])^2)*dthetas[j, k]*noEvent(max(1e-12, Modelica.Math.sin(phis[
        j, k] - 0.5*dphis[j, k])));
    end for;
    crossAreas_2[j, nPhi + 1] = 0.5*((rs[j, nPhi] + 0.5*drs[j, nPhi])^2 - (rs[
      j, nPhi] - 0.5*drs[j, nPhi])^2)*dthetas[j, nPhi]*(if closedDim_2[j]
       then 1e-12 else noEvent(max(1e-12, Modelica.Math.sin(phis[j, nPhi] + 0.5
      *dphis[j, nPhi]))));
  end for;
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      dlengths_1[j, k] = rs[j, k]*Modelica.Math.sin(phis[j, k])*dthetas[j, k];
      dlengths_2[j, k] = rs[j, k]*dphis[j, k];
    end for;
  end for;
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      cs_1[j, k] = rs[j, k]*Modelica.Math.sin(thetas[j, k])*Modelica.Math.sin(
        phis[j, k]);
      cs_2[j, k] = rs[j, k]*Modelica.Math.cos(phis[j, k]);
    end for;
  end for;
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      // Faces at r = const: r^2*dtheta*(cos(phi_lower) - cos(phi_upper))
      surfaceAreas_3a[j, k] = (rs[j, k] - 0.5*drs[j, k])^2*dthetas[j, k]*(
        Modelica.Math.cos(phis[j, k] - 0.5*dphis[j, k]) - Modelica.Math.cos(
        phis[j, k] + 0.5*dphis[j, k]));
      surfaceAreas_3b[j, k] = (rs[j, k] + 0.5*drs[j, k])^2*dthetas[j, k]*(
        Modelica.Math.cos(phis[j, k] - 0.5*dphis[j, k]) - Modelica.Math.cos(
        phis[j, k] + 0.5*dphis[j, k]));
    end for;
  end for;
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Spherical shell, or a part of one, divided around its axis (dimension 1) and along the angle <code>phi</code> from its pole (dimension 2), with one volume over the radius. It fits thin shells.</p>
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
l_phi = r_m*dphi
</pre>
<p>Side 3 is the inner surface (<code>surfaceAreas_3a</code>) and the outer surface (<code>surfaceAreas_3b</code>).</p>
<h4>Assumptions and limits</h4>
<ul>
<li>No heat passes a pole (<code>phi</code> = 0 or 180 degrees), whatever is connected there.</li>
<li>The path around the axis is the arc at the middle radius and the middle <code>phi</code> of a volume. It is much shorter near a pole, so a volume that reaches a pole, or from pole to pole, gives only a rough value.</li>
</ul>
<h4>Use</h4>
<ul>
<li>In a whole circle, connect <code>port_a1</code> to <code>port_b1</code>, volume by volume. With these ports open, no heat flows between the last sector and the first.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Sphere_2D_theta_phi;
