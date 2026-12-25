within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
model Sphere_3D "Sphere | 3D | Divided in r, theta and phi"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.PartialGeometry_3D(
      final ns={nR,nTheta,nPhi}, final figure=3, final hasPoles_3=true);
  parameter Integer nR(min=1) = 1 "# of nodes in r-direction";
  parameter Integer nTheta(min=1) = 1 "# of nodes in theta-direction";
  parameter Integer nPhi(min=1) = 1 "# of nodes in phi-direction";
  input SI.Length r_inner = 0 "Inner radius" annotation(Dialog(group="Inputs"));
  input SI.Length r_outer = 1 "Specify outer radius or drs in r-dimension" annotation(Dialog(group="Inputs"));
  input SI.Angle angle_theta(min=0,max=2*Modelica.Constants.pi) = 2*Modelica.Constants.pi "Specify overall angle or dthetas in theta-dimension" annotation(Dialog(group="Inputs"));
  input SI.Angle angle_phi(min=0,max=Modelica.Constants.pi) = Modelica.Constants.pi "Specify overall angle or dphis in phi-dimension" annotation(Dialog(group="Inputs"));
  input SI.Length drs[nR,nTheta,nPhi](each min=0) = fill((r_outer-r_inner)/nR,nR,nTheta,nPhi) "Unit volume lengths of r-dimension" annotation(Dialog(group="Inputs"));
  input SI.Angle dthetas[nR,nTheta,nPhi](each min=0) = fill(angle_theta/nTheta,nR,nTheta,nPhi)  "Unit volume angles of theta-dimension" annotation(Dialog(group="Inputs"));
  input SI.Angle dphis[nR,nTheta,nPhi](each min=0) = fill(angle_phi/nPhi,nR,nTheta,nPhi) "Unit volume angles of phi-dimension" annotation(Dialog(group="Inputs"));
  SI.Length rs[nR,nTheta,nPhi] "Position in r-dimension";
  SI.Angle thetas[nR,nTheta,nPhi] "Position in theta-dimension";
  SI.Angle phis[nR,nTheta,nPhi] "Position in phi-dimension";
initial equation
  closedDim_1 = fill(false,nTheta,nPhi);
  for i in 1:nR loop
    for j in 1:nPhi loop
      if abs(sum(dthetas[i, :, j]) - 2*Modelica.Constants.pi) < 1e-6 then
        closedDim_2[i,j] = true;
      else
        closedDim_2[i,j] = false;
      end if;
    end for;
  end for;
  // From pole to pole counts as closed: the end volumes get no half length up to a face, since no heat passes a pole.
  for i in 1:nR loop
    for j in 1:nTheta loop
      if abs(sum(dphis[i, j, :]) - Modelica.Constants.pi) < 1e-6 then
        closedDim_3[i,j] = true;
      else
        closedDim_3[i,j] = false;
      end if;
    end for;
  end for;
equation
  // Equations, not an algorithm section: a tool must be able to differentiate Vs.
  // With an algorithm section, OpenModelica (and Dymola in some models) could not
  // keep materials.T as the conduction states and ignored Ts_start.
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      rs[1,j,k] = r_inner + 0.5*drs[1, j, k];
      for i in 2:nR loop
        rs[i, j, k] = r_inner + sum(drs[1:i - 1, j, k]) + 0.5*drs[i, j, k];
      end for;
    end for;
  end for;
  for i in 1:nR loop
    for k in 1:nPhi loop
      thetas[i, 1, k] = 0.5*dthetas[i, 1, k];
      for j in 2:nTheta loop
        thetas[i, j, k] = sum(dthetas[i, 1:j - 1, k]) + 0.5*dthetas[i, j, k];
      end for;
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      phis[i, j, 1] = 0.5*dphis[i, j, 1];
      for k in 2:nPhi loop
        phis[i, j, k] = sum(dphis[i, j, 1:k - 1]) + 0.5*dphis[i, j, k];
      end for;
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      for k in 1:nPhi loop
        Vs[i,j,k] = 1/3*((rs[i,j,k]+0.5*drs[i,j,k])^3-(rs[i,j,k]-0.5*drs[i,j,k])^3)
          *dthetas[i,j,k]
          *(-Modelica.Math.cos(phis[i,j,k]+0.5*dphis[i, j, k])+Modelica.Math.cos(phis[i,j,k]-0.5*dphis[i, j, k]));
      end for;
    end for;
  end for;
  for j in 1:nTheta loop
    for k in 1:nPhi loop
      for i in 1:nR loop
        crossAreas_1[i,j,k] =
          (rs[i,j,k]-0.5*drs[i,j,k])^2
          *dthetas[i, j, k]
          *(-Modelica.Math.cos(phis[i,j,k]+0.5*dphis[i,j,k])+
            Modelica.Math.cos(phis[i,j,k]-0.5*dphis[i,j,k]));
      end for;
      crossAreas_1[nR + 1,j,k] =
          (rs[nR,j,k]+0.5*drs[nR,j,k])^2
          *dthetas[nR, j, k]
          *(-Modelica.Math.cos(phis[nR,j,k]+0.5*dphis[nR,j,k])+
            Modelica.Math.cos(phis[nR,j,k]-0.5*dphis[nR,j,k]));
    end for;
  end for;
  for i in 1:nR loop
    for k in 1:nPhi loop
      for j in 1:nTheta loop
        // Faces at theta = const: half-plane sectors, 1/2*(r_out^2 - r_in^2)*dphi
        crossAreas_2[i,j,k] =
          0.5*((rs[i,j,k]+0.5*drs[i,j,k])^2-(rs[i,j,k]-0.5*drs[i,j,k])^2)
          *dphis[i,j,k];
      end for;
      crossAreas_2[i,nTheta+1,k] =
          0.5*((rs[i,nTheta,k]+0.5*drs[i,nTheta,k])^2-(rs[i,nTheta,k]-0.5*drs[i,nTheta,k])^2)
          *dphis[i,nTheta,k];
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      for k in 1:nPhi loop
        // Faces at phi = const: cones, 1/2*(r_out^2 - r_in^2)*dtheta*sin(phi) at the face
        crossAreas_3[i,j,k] =
          0.5*((rs[i,j,k]+0.5*drs[i,j,k])^2-(rs[i,j,k]-0.5*drs[i,j,k])^2)
          *dthetas[i,j,k]
          *noEvent(max(1e-12, Modelica.Math.sin(phis[i,j,k]-0.5*dphis[i,j,k])));
      end for;
      crossAreas_3[i,j,nPhi+1] =
          0.5*((rs[i,j,nPhi]+0.5*drs[i,j,nPhi])^2-(rs[i,j,nPhi]-0.5*drs[i,j,nPhi])^2)
          *dthetas[i,j,nPhi]
          *(if closedDim_3[i,j] then 1e-12 else noEvent(max(1e-12, Modelica.Math.sin(phis[i,j,nPhi]+0.5*dphis[i,j,nPhi]))));
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      for k in 1:nPhi loop
        dlengths_1[i,j,k] = drs[i, j, k];
        dlengths_2[i,j,k] = rs[i,j,k]*Modelica.Math.sin(phis[i,j,k])*dthetas[i, j, k];
        dlengths_3[i,j,k] = rs[i,j,k]*dphis[i, j, k];
      end for;
    end for;
  end for;
  for i in 1:nR loop
    for j in 1:nTheta loop
      for k in 1:nPhi loop
        cs_1[i,j,k] = rs[i,j,k]*Modelica.Math.cos(thetas[i,j,k])*Modelica.Math.sin(phis[i,j,k]);
        cs_2[i,j,k] = rs[i,j,k]*Modelica.Math.sin(thetas[i,j,k])*Modelica.Math.sin(phis[i,j,k]);
        cs_3[i,j,k] = rs[i,j,k]*Modelica.Math.cos(phis[i,j,k]);
      end for;
    end for;
  end for;
  annotation (
    defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Ball or spherical shell, or a part of one, divided along its radius, around its axis and along the angle <code>phi</code> from its pole, which are dimensions 1, 2 and 3.</p>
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
l_r = r_b - r_a
l_theta = r_m*sin(phi_m)*dtheta
l_phi = r_m*dphi
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>No heat passes a pole (<code>phi</code> = 0 or 180 degrees), whatever is connected there.</li>
<li>The path around the axis is the arc at the middle radius and the middle <code>phi</code> of a volume. It is much shorter near a pole, so a volume that reaches a pole, or from pole to pole, gives only a rough value.</li>
</ul>
<h4>Use</h4>
<ul>
<li>In a whole circle, connect <code>port_a2</code> to <code>port_b2</code>, volume by volume. With these ports open, no heat flows between the last sector and the first.</li>
<li>In a body without a hole (<code>r_inner</code> = 0) the face at <code>port_a1</code> has no area. Hide the state there (<code>exposeState_a1 = false</code>) and use <code>ParabolicFlux</code>, for trace substances <code>ParabolicFluxMass</code>: it finds the value at the center itself and is exact for steady, uniform heating at constant conductivity. With <code>ForwardDifference_1O</code> or <code>ForwardDifferenceMass_1O</code> expose the state, because otherwise nothing sets the value at the port. That costs accuracy: the innermost volume then has the value of its center.</li>
<li><code>PartialGeometry_1D</code> has the rules that all geometries share: node sizes given as arrays, angles, and sides a and b.</li>
</ul>
</html>"));
end Sphere_3D;
