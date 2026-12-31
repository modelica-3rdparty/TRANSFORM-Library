within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylindrical.SolutionMethods;
model AxVolCentered_1DRadial
  "1-D Radial | Axially Volume Centered | 2nd Order Central Finite Difference"
  import      Modelica.Units.SI;
  import Modelica.Constants.pi;
  extends BaseClasses.Partial_FDCond_Cylinder;
  SI.Length[nR - 1] dr={rs[i + 1] - rs[i] for i in 1:nR - 1}
    "Radial nodal spacing";
  SI.Length[nZ] dz={if i == 1 then 2*zs[i] else 2*(zs[i] - zs[i - 1]) -
      dz[i - 1] for i in 1:nZ} "Height of each axial volume";
  // noEvent: without it, a wrong zs stops the run with a division by zero before the message below
  Real beta_max = noEvent(if min(dz) > 0 then max(dr)/min(dz) else 0) "Maximum skewness of dr/dz";
  Real beta_min = min(dr)/max(dz) "Minimum skewness of dr/dz";
equation
  assert(min(dz) > 0,
    "zs must be the centers of the axial volumes, the first at half a volume height above the bottom. The default of zs, nodes from 0 to length, does not fit this method.");
  assert(abs(sum(dz) - length) <= 1e-2*length,
    "The axial volumes around the centers zs must add up to length");
  /* 

  Energy Equations with Boundary Conditions specified externally.
  dE/dt = q_r + q_(r+dr) + q'''*V
  where q = -lambda*A*dT/dx

  Format:
  rho_ij*cp_ij*V_ij*der(T_ij) = 
    q_(i-1/2,j)
  + q_(i+1/2,j)
  + q'''*V_ij
  
  */
if energyDynamics == Modelica.Fluid.Types.Dynamics.SteadyState then
  /* Center Nodes */
    for i in 2:nR - 1 loop
      for j in 2:nZ - 1 loop
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
      0 =-0.5*(lambda[i, j] + lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])
          *dz[j]*(Ts[i, j] - Ts[i - 1, j])/dr[i - 1] - 0.5*(lambda[i, j] +
          lambda[i + 1, j])*2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[
          i + 1, j])/dr[i] + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Inner Edge */
  for i in 1:1 loop
      for j in 2:nZ - 1 loop
      A_inner[j] =2*pi*rs[i]*dz[j];
        Vs[i, j] = pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*dz[j];
        Ts[i, j] = heatPorts_inner[j].T;
      0 =heatPorts_inner[j].Q_flow - 0.5*(lambda[i, j] + lambda[i + 1, j])
          *2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] +
          q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Outer Edge */
    for i in nR:nR loop
      for j in 2:nZ - 1 loop
      A_outer[j] =2*pi*rs[i]*dz[j];
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
      0 =-0.5*(lambda[i, j] + lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])
          *dz[j]*(Ts[i, j] - Ts[i - 1, j])/dr[i - 1] + heatPorts_outer[j].Q_flow
           + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Bottom Edge */
    for i in 2:nR - 1 loop
    for j in 1:1 loop
      A_bottom[i] =pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]));
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
        Ts[i, j] = heatPorts_bottom[i].T;
      0 =-0.5*(lambda[i, j] + lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])
          *dz[j]*(Ts[i, j] - Ts[i - 1, j])/dr[i - 1] - 0.5*(lambda[i, j] +
          lambda[i + 1, j])*2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[
          i + 1, j])/dr[i] + heatPorts_bottom[i].Q_flow + q_ppp[i, j]*Vs[
          i, j];
    end for;
  end for;
  /* Top Edge */
    for i in 2:nR - 1 loop
      for j in nZ:nZ loop
      A_top[i] =pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[i -
          1]*dr[i - 1]));
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
        Ts[i, j] = heatPorts_top[i].T;
      0 =-0.5*(lambda[i, j] + lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])
          *dz[j]*(Ts[i, j] - Ts[i - 1, j])/dr[i - 1] - 0.5*(lambda[i, j] +
          lambda[i + 1, j])*2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[
          i + 1, j])/dr[i] + heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[i,
          j];
    end for;
  end for;
  /* Bottom Inner Corner */
  for i in 1:1 loop
    for j in 1:1 loop
      A_inner[j] =2*pi*rs[i]*dz[j];
      A_bottom[i] =pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i]);
        Vs[i, j] = pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*dz[j];
        Ts[i, j] = heatPorts_inner[i].T;
      heatPorts_bottom[i].T =Ts[i, j];
      0 =heatPorts_inner[j].Q_flow - 0.5*(lambda[i, j] + lambda[i + 1, j])
          *2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] +
          heatPorts_bottom[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Top Inner Corner */
  for i in 1:1 loop
      for j in nZ:nZ loop
      A_inner[j] =2*pi*rs[i]*dz[j];
      A_top[i] =pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i]);
        Vs[i, j] = pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*dz[j];
        Ts[i, j] = heatPorts_inner[j].T;
      heatPorts_top[i].T =Ts[i, j];
      0 =heatPorts_inner[j].Q_flow - 0.5*(lambda[i, j] + lambda[i + 1, j])
          *2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] +
          heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Bottom Outer Corner */
    for i in nR:nR loop
    for j in 1:1 loop
      A_outer[j] =2*pi*rs[i]*dz[j];
      A_bottom[i] =pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1]);
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
      heatPorts_bottom[i].T =Ts[i, j];
      0 =-0.5*(lambda[i, j] + lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])
          *dz[j]*(Ts[i, j] - Ts[i - 1, j])/dr[i - 1] + heatPorts_outer[j].Q_flow
           + heatPorts_bottom[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Top Outer Corner */
    for i in nR:nR loop
      for j in nZ:nZ loop
      A_outer[j] =2*pi*rs[i]*dz[j];
      A_top[i] =pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1]);
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
      heatPorts_top[i].T =Ts[i, j];
      0 =-0.5*(lambda[i, j] + lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])
          *dz[j]*(Ts[i, j] - Ts[i - 1, j])/dr[i - 1] + heatPorts_outer[j].Q_flow
           + heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
else
  /* Center Nodes */
    for i in 2:nR - 1 loop
      for j in 2:nZ - 1 loop
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = -0.5*(lambda[i, j] +
          lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])*dz[j]*(Ts[i, j] -
          Ts[i - 1, j])/dr[i - 1] - 0.5*(lambda[i, j] + lambda[i + 1, j])*
          2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] +
          q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Inner Edge */
  for i in 1:1 loop
      for j in 2:nZ - 1 loop
      A_inner[j] =2*pi*rs[i]*dz[j];
        Vs[i, j] = pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*dz[j];
        Ts[i, j] = heatPorts_inner[j].T;
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = heatPorts_inner[j].Q_flow
           - 0.5*(lambda[i, j] + lambda[i + 1, j])*2*pi*(rs[i] + 0.5*dr[i])
          *dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Outer Edge */
    for i in nR:nR loop
      for j in 2:nZ - 1 loop
      A_outer[j] =2*pi*rs[i]*dz[j];
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = -0.5*(lambda[i, j] +
          lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])*dz[j]*(Ts[i, j] -
          Ts[i - 1, j])/dr[i - 1] + heatPorts_outer[j].Q_flow + q_ppp[i,
          j]*Vs[i, j];
    end for;
  end for;
  /* Bottom Edge */
    for i in 2:nR - 1 loop
    for j in 1:1 loop
      A_bottom[i] =pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]));
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
        Ts[i, j] = heatPorts_bottom[i].T;
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = -0.5*(lambda[i, j] +
          lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])*dz[j]*(Ts[i, j] -
          Ts[i - 1, j])/dr[i - 1] - 0.5*(lambda[i, j] + lambda[i + 1, j])*
          2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] +
          heatPorts_bottom[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Top Edge */
    for i in 2:nR - 1 loop
      for j in nZ:nZ loop
      A_top[i] =pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[i -
          1]*dr[i - 1]));
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
        Ts[i, j] = heatPorts_top[i].T;
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = -0.5*(lambda[i, j] +
          lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])*dz[j]*(Ts[i, j] -
          Ts[i - 1, j])/dr[i - 1] - 0.5*(lambda[i, j] + lambda[i + 1, j])*
          2*pi*(rs[i] + 0.5*dr[i])*dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] +
          heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Bottom Inner Corner */
  for i in 1:1 loop
    for j in 1:1 loop
      A_inner[j] =2*pi*rs[i]*dz[j];
      A_bottom[i] =pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i]);
        Vs[i, j] = pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*dz[j];
        Ts[i, j] = heatPorts_inner[i].T;
      heatPorts_bottom[i].T =Ts[i, j];
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = heatPorts_inner[j].Q_flow
           - 0.5*(lambda[i, j] + lambda[i + 1, j])*2*pi*(rs[i] + 0.5*dr[i])
          *dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] + heatPorts_bottom[i].Q_flow
           + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Top Inner Corner */
  for i in 1:1 loop
      for j in nZ:nZ loop
      A_inner[j] =2*pi*rs[i]*dz[j];
      A_top[i] =pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i]);
        Vs[i, j] = pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*dz[j];
        Ts[i, j] = heatPorts_inner[j].T;
      heatPorts_top[i].T =Ts[i, j];
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = heatPorts_inner[j].Q_flow
           - 0.5*(lambda[i, j] + lambda[i + 1, j])*2*pi*(rs[i] + 0.5*dr[i])
          *dz[j]*(Ts[i, j] - Ts[i + 1, j])/dr[i] + heatPorts_top[i].Q_flow
           + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Bottom Outer Corner */
    for i in nR:nR loop
    for j in 1:1 loop
      A_outer[j] =2*pi*rs[i]*dz[j];
      A_bottom[i] =pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1]);
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
      heatPorts_bottom[i].T =Ts[i, j];
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = -0.5*(lambda[i, j] +
          lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])*dz[j]*(Ts[i, j] -
          Ts[i - 1, j])/dr[i - 1] + heatPorts_outer[j].Q_flow +
          heatPorts_bottom[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Top Outer Corner */
    for i in nR:nR loop
      for j in nZ:nZ loop
      A_outer[j] =2*pi*rs[i]*dz[j];
      A_top[i] =pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1]);
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
      heatPorts_top[i].T =Ts[i, j];
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = -0.5*(lambda[i, j] +
          lambda[i - 1, j])*2*pi*(rs[i] - 0.5*dr[i - 1])*dz[j]*(Ts[i, j] -
          Ts[i - 1, j])/dr[i - 1] + heatPorts_outer[j].Q_flow +
          heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}})), Documentation(info="<html>
<p><code>AxVolCentered_2D</code> without conduction in the axial direction; its other properties, limits and the choice of <code>zs</code> are the same. The figure shows the nodes of the 2-D method; here only the neighbors in the radial direction exchange heat.</p>
<h4>Equations</h4>
<p>For a node with the area <code>A_a</code> halfway to the node inside of it at the distance <code>dr_a</code>, and <code>A_b</code> halfway to the node outside at <code>dr_b</code>:</p>
<pre>
d*cp*V*der(T) = lambda*A_a*(T_inside - T)/dr_a + lambda*A_b*(T_outside - T)/dr_b + q_ppp*V
</pre>
<p>The conductivity between two nodes is the mean of the two.</p>
<p><img src=\"modelica://TRANSFORM/Resources/Images/NonPowerPoint/FiniteDifference/FD_AxVolCentered_2DCyl.PNG\" alt=\"Finite-difference stencil for a 2-D cylinder, volume-centered in the axial direction\"/></p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Cylindrical/SolutionMethods/AxVolCentered_1DRadial.html\">Finite difference cylinder</a> (web page).</p>
</html>"));
end AxVolCentered_1DRadial;
