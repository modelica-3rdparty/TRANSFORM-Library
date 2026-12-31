within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylindrical.SolutionMethods;
model AxVolCentered_1DAxial
  "1-D Axial | Axially Volume Centered | 2nd Order Central Finite Difference"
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
  dE/dt = q_z + q_(z+dz) + q'''*V
  where q = -lambda*A*dT/dx

  Format:
  rho_ij*cp_ij*V_ij*der(T_ij) = 
  q_(i,j-1/2)
  + q_(i,j+1/2)
  + q'''*V_ij
  
  */
if energyDynamics == Modelica.Fluid.Types.Dynamics.SteadyState then
  /* Center Nodes */
    for i in 2:nR - 1 loop
      for j in 2:nZ - 1 loop
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
      0 =-0.5*(lambda[i, j] + lambda[i, j - 1])*pi*(rs[i]*(dr[i] + dr[i -
          1]) + 0.25*(dr[i]*dr[i] - dr[i - 1]*dr[i - 1]))*(Ts[i, j] - Ts[
          i, j - 1])/(0.5*(dz[j] + dz[j - 1])) - 0.5*(lambda[i, j] +
          lambda[i, j + 1])*pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*
          dr[i] - dr[i - 1]*dr[i - 1]))*(Ts[i, j] - Ts[i, j + 1])/(0.5*(
          dz[j] + dz[j + 1])) + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Inner Edge */
  for i in 1:1 loop
      for j in 2:nZ - 1 loop
      A_inner[j] =2*pi*rs[i]*dz[j];
        Vs[i, j] = pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*dz[j];
        Ts[i, j] = heatPorts_inner[j].T;
      0 =heatPorts_inner[j].Q_flow - 0.5*(lambda[i, j] + lambda[i, j - 1])
          *pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*(Ts[i, j] - Ts[i, j - 1])/(
          0.5*(dz[j] + dz[j - 1])) - 0.5*(lambda[i, j] + lambda[i, j + 1])
          *pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*(Ts[i, j] - Ts[i, j + 1])/(
          0.5*(dz[j] + dz[j + 1])) + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Outer Edge */
    for i in nR:nR loop
      for j in 2:nZ - 1 loop
      A_outer[j] =2*pi*rs[i]*dz[j];
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
      0 =+heatPorts_outer[j].Q_flow - 0.5*(lambda[i, j] + lambda[i, j - 1])
          *pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*(Ts[i, j] - Ts[
          i, j - 1])/(0.5*(dz[j] + dz[j - 1])) - 0.5*(lambda[i, j] +
          lambda[i, j + 1])*pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])
          *(Ts[i, j] - Ts[i, j + 1])/(0.5*(dz[j] + dz[j + 1])) + q_ppp[i,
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
      0 =+heatPorts_bottom[i].Q_flow - 0.5*(lambda[i, j] + lambda[i, j + 1])
          *pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[i - 1]*
          dr[i - 1]))*(Ts[i, j] - Ts[i, j + 1])/(0.5*(dz[j] + dz[j + 1])) +
          q_ppp[i, j]*Vs[i, j];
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
      0 =-0.5*(lambda[i, j] + lambda[i, j - 1])*pi*(rs[i]*(dr[i] + dr[i -
          1]) + 0.25*(dr[i]*dr[i] - dr[i - 1]*dr[i - 1]))*(Ts[i, j] - Ts[
          i, j - 1])/(0.5*(dz[j] + dz[j - 1])) + heatPorts_top[i].Q_flow +
          q_ppp[i, j]*Vs[i, j];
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
      0 =heatPorts_inner[j].Q_flow + heatPorts_bottom[i].Q_flow - 0.5*(
          lambda[i, j] + lambda[i, j + 1])*pi*(rs[i]*dr[i] + 0.25*dr[i]*
          dr[i])*(Ts[i, j] - Ts[i, j + 1])/(0.5*(dz[j] + dz[j + 1])) +
          q_ppp[i, j]*Vs[i, j];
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
      0 =heatPorts_inner[j].Q_flow - 0.5*(lambda[i, j] + lambda[i, j - 1])
          *pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*(Ts[i, j] - Ts[i, j - 1])/(
          0.5*(dz[j] + dz[j - 1])) + heatPorts_top[i].Q_flow + q_ppp[i, j]
          *Vs[i, j];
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
      0 =+heatPorts_outer[j].Q_flow + heatPorts_bottom[i].Q_flow - 0.5*(
          lambda[i, j] + lambda[i, j + 1])*pi*(rs[i]*dr[i - 1] - 0.25*dr[
          i - 1]*dr[i - 1])*(Ts[i, j] - Ts[i, j + 1])/(0.5*(dz[j] + dz[j +
          1])) + q_ppp[i, j]*Vs[i, j];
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
      0 =+heatPorts_outer[j].Q_flow - 0.5*(lambda[i, j] + lambda[i, j - 1])
          *pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*(Ts[i, j] - Ts[
          i, j - 1])/(0.5*(dz[j] + dz[j - 1])) + heatPorts_top[i].Q_flow +
          q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
else
  /* Center Nodes */
    for i in 2:nR - 1 loop
      for j in 2:nZ - 1 loop
        Vs[i, j] = pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[
          i - 1]*dr[i - 1]))*dz[j];
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = -0.5*(lambda[i, j] +
          lambda[i, j - 1])*pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*
          dr[i] - dr[i - 1]*dr[i - 1]))*(Ts[i, j] - Ts[i, j - 1])/(0.5*(
          dz[j] + dz[j - 1])) - 0.5*(lambda[i, j] + lambda[i, j + 1])*pi*(
          rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*dr[i] - dr[i - 1]*dr[i -
          1]))*(Ts[i, j] - Ts[i, j + 1])/(0.5*(dz[j] + dz[j + 1])) +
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
           - 0.5*(lambda[i, j] + lambda[i, j - 1])*pi*(rs[i]*dr[i] + 0.25*
          dr[i]*dr[i])*(Ts[i, j] - Ts[i, j - 1])/(0.5*(dz[j] + dz[j - 1]))
           - 0.5*(lambda[i, j] + lambda[i, j + 1])*pi*(rs[i]*dr[i] + 0.25*
          dr[i]*dr[i])*(Ts[i, j] - Ts[i, j + 1])/(0.5*(dz[j] + dz[j + 1]))
           + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
  /* Outer Edge */
    for i in nR:nR loop
      for j in 2:nZ - 1 loop
      A_outer[j] =2*pi*rs[i]*dz[j];
        Vs[i, j] = pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*dz[j];
        Ts[i, j] = heatPorts_outer[j].T;
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = +heatPorts_outer[j].Q_flow
           - 0.5*(lambda[i, j] + lambda[i, j - 1])*pi*(rs[i]*dr[i - 1] - 0.25
          *dr[i - 1]*dr[i - 1])*(Ts[i, j] - Ts[i, j - 1])/(0.5*(dz[j] +
          dz[j - 1])) - 0.5*(lambda[i, j] + lambda[i, j + 1])*pi*(rs[i]*
          dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*(Ts[i, j] - Ts[i, j + 1])/
          (0.5*(dz[j] + dz[j + 1])) + q_ppp[i, j]*Vs[i, j];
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
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = +heatPorts_bottom[i].Q_flow
           - 0.5*(lambda[i, j] + lambda[i, j + 1])*pi*(rs[i]*(dr[i] + dr[
          i - 1]) + 0.25*(dr[i]*dr[i] - dr[i - 1]*dr[i - 1]))*(Ts[i, j] -
          Ts[i, j + 1])/(0.5*(dz[j] + dz[j + 1])) + q_ppp[i, j]*Vs[i, j];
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
          lambda[i, j - 1])*pi*(rs[i]*(dr[i] + dr[i - 1]) + 0.25*(dr[i]*
          dr[i] - dr[i - 1]*dr[i - 1]))*(Ts[i, j] - Ts[i, j - 1])/(0.5*(
          dz[j] + dz[j - 1])) + heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[
          i, j];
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
           + heatPorts_bottom[i].Q_flow - 0.5*(lambda[i, j] + lambda[i, j +
          1])*pi*(rs[i]*dr[i] + 0.25*dr[i]*dr[i])*(Ts[i, j] - Ts[i, j + 1])
          /(0.5*(dz[j] + dz[j + 1])) + q_ppp[i, j]*Vs[i, j];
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
           - 0.5*(lambda[i, j] + lambda[i, j - 1])*pi*(rs[i]*dr[i] + 0.25*
          dr[i]*dr[i])*(Ts[i, j] - Ts[i, j - 1])/(0.5*(dz[j] + dz[j - 1]))
           + heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[i, j];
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
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = +heatPorts_outer[j].Q_flow
           + heatPorts_bottom[i].Q_flow - 0.5*(lambda[i, j] + lambda[i, j +
          1])*pi*(rs[i]*dr[i - 1] - 0.25*dr[i - 1]*dr[i - 1])*(Ts[i, j] -
          Ts[i, j + 1])/(0.5*(dz[j] + dz[j + 1])) + q_ppp[i, j]*Vs[i, j];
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
        d[i, j]*cp[i, j]*Vs[i, j]*der(Ts[i, j]) = +heatPorts_outer[j].Q_flow
           - 0.5*(lambda[i, j] + lambda[i, j - 1])*pi*(rs[i]*dr[i - 1] - 0.25
          *dr[i - 1]*dr[i - 1])*(Ts[i, j] - Ts[i, j - 1])/(0.5*(dz[j] +
          dz[j - 1])) + heatPorts_top[i].Q_flow + q_ppp[i, j]*Vs[i, j];
    end for;
  end for;
end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}})), Documentation(info="<html>
<p><code>AxVolCentered_2D</code> without conduction in the radial direction; its other properties, limits and the choice of <code>zs</code> are the same. The figure shows the nodes of the 2-D method; here only the neighbors in the axial direction exchange heat.</p>
<h4>Equations</h4>
<p>For a node with the cross section <code>A</code>, with the nodes below and above at the distances <code>dz_a</code> and <code>dz_b</code>:</p>
<pre>
d*cp*V*der(T) = lambda*A*(T_below - T)/dz_a + lambda*A*(T_above - T)/dz_b + q_ppp*V
</pre>
<p>The conductivity between two nodes is the mean of the two.</p>
<p><img src=\"modelica://TRANSFORM/Resources/Images/NonPowerPoint/FiniteDifference/FD_AxVolCentered_2DCyl.PNG\" alt=\"Finite-difference stencil for a 2-D cylinder, volume-centered in the axial direction\"/></p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Cylindrical/SolutionMethods/AxVolCentered_1DAxial.html\">Finite difference cylinder</a> (web page).</p>
</html>"));
end AxVolCentered_1DAxial;
