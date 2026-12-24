within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Cylinder_2D_theta_z "Cylinder | 2D | Divided in theta and z"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_2D(
      final ns={nTheta,nZ}, final figure=2);
  parameter Integer nTheta(min=1) = 1 "# of nodes in theta-direction";
  parameter Integer nZ(min=1) = 1 "# of nodes in z-direction";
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
  input SI.Length length_z=1 "Specify overall length or dzs in z-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length drs[nTheta,nZ](each min=0) = fill(
    r_outer - r_inner,
    nTheta,
    nZ) "Unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Angle dthetas[nTheta,nZ](each min=0) = fill(
    angle_theta/nTheta,
    nTheta,
    nZ) "Unit volume angles of theta-dimension"
    annotation (Dialog(group="Inputs"));
  input SI.Length dzs[nTheta,nZ](each min=0) = fill(
    (length_z)/nZ,
    nTheta,
    nZ) "Unit volume lengths of z-dimension"
    annotation (Dialog(group="Inputs"));
  SI.Length rs[nTheta,nZ] "Position in r-dimension";
  SI.Angle thetas[nTheta,nZ] "Position in theta-dimension";
  SI.Length zs[nTheta,nZ] "Position in z-dimension";
initial equation
  for i in 1:nZ loop
    if abs(sum(dthetas[:, i]) - 2*Modelica.Constants.pi) < 1e-6 then
      closedDim_1[i] = true;
    else
      closedDim_1[i] = false;
    end if;
  end for;
  closedDim_2 = fill(false,nTheta);
equation
  // Equations, not an algorithm section: a tool must be able to differentiate Vs.
  // With an algorithm section, OpenModelica (and Dymola in some models) could not
  // keep materials.T as the conduction states and ignored Ts_start.
  for j in 1:nTheta loop
    for k in 1:nZ loop
      rs[j, k] = r_inner + 0.5*drs[j, k];
    end for;
  end for;
  for k in 1:nZ loop
    thetas[1, k] = 0.5*dthetas[1, k];
    for j in 2:nTheta loop
      thetas[j, k] = sum(dthetas[1:j - 1, k]) + 0.5*dthetas[j, k];
    end for;
  end for;
  for j in 1:nTheta loop
    zs[j, 1] = 0.5*dzs[j, 1];
    for k in 2:nZ loop
      zs[j, k] = sum(dzs[j, 1:k - 1]) + 0.5*dzs[j, k];
    end for;
  end for;
  for j in 1:nTheta loop
    for k in 1:nZ loop
      Vs[j, k] = 0.5*((rs[j, k] + 0.5*drs[j, k])^2 - (rs[j, k] - 0.5*drs[j, k])
        ^2)*dthetas[j, k]*dzs[j, k];
    end for;
  end for;
  for k in 1:nZ loop
    for j in 1:nTheta loop
      crossAreas_1[j, k] = drs[j, k]*dzs[j, k];
    end for;
    crossAreas_1[nTheta + 1, k] = drs[nTheta, k]*dzs[nTheta, k];
  end for;
  for j in 1:nTheta loop
    for k in 1:nZ loop
      crossAreas_2[j, k] = 0.5*((rs[j, k] + 0.5*drs[j, k])^2 - (rs[j, k] - 0.5
        *drs[j, k])^2)*dthetas[j, k];
    end for;
    crossAreas_2[j, nZ + 1] = 0.5*((rs[j, nZ] + 0.5*drs[j, nZ])^2 - (rs[j, nZ]
       - 0.5*drs[j, nZ])^2)*dthetas[j, nZ];
  end for;
  for j in 1:nTheta loop
    for k in 1:nZ loop
      dlengths_1[j, k] = rs[j, k]*dthetas[j, k];
      dlengths_2[j, k] = dzs[j, k];
    end for;
  end for;
  for j in 1:nTheta loop
    for k in 1:nZ loop
      cs_1[j, k] = rs[j, k]*Modelica.Math.sin(thetas[j, k]);
      cs_2[j, k] = zs[j, k];
    end for;
  end for;
  for j in 1:nTheta loop
    for k in 1:nZ loop
      surfaceAreas_3a[j, k] = r_inner*dthetas[j, k]*dzs[j, k];
      surfaceAreas_3b[j, k] = (r_inner + drs[j, k])*dthetas[j, k]*dzs[j, k];
    end for;
  end for;
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Wall of a tube, or a sector of it, divided around its axis (dimension 1) and along it (dimension 2), with one volume over the radius. It fits thin walls whose temperature changes around and along the tube.</p>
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
l_z = dz
</pre>
<p>Side 3 is the inner surface (<code>surfaceAreas_3a</code>) and the outer surface (<code>surfaceAreas_3b</code>).</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The path around the axis is the arc at the middle radius of a volume. In a thick ring the inner part conducts better than that: divide the radius too.</li>
</ul>
<h4>Use</h4>
<ul>
<li>In a whole circle, connect <code>port_a1</code> to <code>port_b1</code>, volume by volume. With these ports open, no heat flows between the last sector and the first.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Cylinder_2D_theta_z;
