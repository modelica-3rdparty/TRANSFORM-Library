within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Cylindrical.BaseClasses;
partial model Partial_FDCond_Cylinder "Base class for finite difference conduction methods in a cylinder"
  import      Modelica.Units.SI;
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Constants.pi;
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Cylindrical.BaseClasses.Partial_BaseFDCond_Cylinder;
  SI.Volume V_total=pi*(r_outer^2 - r_inner^2)*length
    "Total cylinder volume";
  SI.Volume Vs[nR,nZ] "Volume of each node";
  final parameter SI.Volume Vs_start[nR,nZ](each fixed=false) "Volume of each node at the start, which sets its mass";
  SI.Temperature T_max "Maximum temperature";
  SI.Temperature T_effective
    "Effective (volume weighted average) temperature";
  SI.Temperature T_innerAvg "Average temperature of the inner surface nodes";
  SI.Temperature T_outerAvg "Average temperature of the outer surface nodes";
  SI.Temperature T_topAvg "Average temperature of the top face nodes";
  SI.Temperature T_bottomAvg "Average temperature of the bottom face nodes";
  SI.Temperature Ts[nR,nZ](start=Ts_start, each stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer))
    "Nodal temperatures";
  SI.Power Q_gen_total "Total heat generation rate";
  SI.Power[nR,nZ] Q_gen "Heat generation rate at each node";
  SI.Power Q_flow_innerTotal "Total heat flow rate into the inner surface";
  SI.Power Q_flow_outerTotal "Total heat flow rate into the outer surface";
  SI.Power Q_flow_topTotal "Total heat flow rate into the top face";
  SI.Power Q_flow_bottomTotal "Total heat flow rate into the bottom face";
  SI.Area[nZ] A_inner "Area of each inner surface node";
  SI.Area[nZ] A_outer "Area of each outer surface node";
  SI.Area[nR] A_bottom "Area of each bottom face node";
  SI.Area[nR] A_top "Area of each top face node";
  SI.Density d_effective "Volume averaged effective density";
  SI.Density d[nR,nZ] "Mass of each node, that of its size at the start, divided by its current volume";
  SI.ThermalConductivity lambda_effective
    "Volume averaged effective thermal conductivity";
  SI.ThermalConductivity[nR,nZ] lambda "Thermal conductivity";
  SI.SpecificHeatCapacity cp_effective
    "Volume averaged specific heat capacity";
  SI.SpecificHeatCapacity[nR,nZ] cp "Specific heat capacity";
  Boolean above[size(Material.Ts_event, 1),nR,nZ]={{{Ts[i, j] > Material.Ts_event[k] for j in 1:nZ} for i in 1:nR} for k in 1:size(Material.Ts_event, 1)}
    "= true above each temperature of Material.Ts_event: there the solver stops";
  SI.ThermalResistance R_cond_axial
    "Approximate resistance to conduction in axial direction";
  SI.ThermalResistance R_cond_radial
    "Approximate resistance to conduction in radial direction";
protected
  Modelica.Blocks.Interfaces.RealInput[nR,nZ] q_ppp(each unit="W/m3")
    "Needed to connect to conditional connector";
  SI.Temperature[nR,nZ] T_volavg "Volume weighted temperature";
  SI.Density d_volavg[nR,nZ] "Volume weighted density";
  SI.ThermalConductivity[nR,nZ] lambda_volavg
    "Volume weighted thermal conductivity";
  SI.SpecificHeatCapacity[nR,nZ] cp_volavg
    "Volume weighted heat capacity";
  SI.Volume V_nodes = sum(Vs) "Volume of all nodes; not exactly V_total if their positions are rounded";
initial equation
  Vs_start = Vs;
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(Ts) = zeros(nR, nZ);
  elseif energyDynamics == Dynamics.FixedInitial then
    Ts = Ts_start;
  end if;
equation
  T_effective = sum(T_volavg);
T_innerAvg =sum(heatPorts_inner.T)/nZ;
T_outerAvg =sum(heatPorts_outer.T)/nZ;
T_topAvg =sum(heatPorts_top.T)/nR;
T_bottomAvg =sum(heatPorts_bottom.T)/nR;
connect(q_ppp,q_ppp_input);
if not use_q_ppp then
  q_ppp =zeros(nR, nZ);
end if;
  for i in 1:nR loop
    for j in 1:nZ loop
    Q_gen[i,j] =q_ppp[i, j]*Vs[i, j];
    T_volavg[i,j] =Ts[i, j]*Vs[i, j]/V_nodes;
  end for;
end for;
Q_gen_total = sum(Q_gen);
Q_flow_innerTotal = sum(heatPorts_inner.Q_flow);
Q_flow_outerTotal = sum(heatPorts_outer.Q_flow);
Q_flow_topTotal = sum(heatPorts_top.Q_flow);
Q_flow_bottomTotal = sum(heatPorts_bottom.Q_flow);
  T_max = max(Ts);
  // Only a warning: such runs went on before. noEvent: no search for the time of crossing. initial(): the
  // iterations of the start may pass values outside. 0.1 K: the error of the solver at a limit.
  assert(initial() or noEvent(min(Ts) >= Material.T_lowest - 0.1 and T_max <= Material.T_highest + 0.1), "The temperature in the cylinder leaves the range of its material " + Material.mediumName + ", " + String(Material.T_lowest) + " to " + String(Material.T_highest) + " K. Outside it the properties are extrapolated.", AssertionLevel.warning);
  for i in 1:nR loop
    for j in 1:nZ loop
      // The nodes store the heat of a fixed mass, so d follows the size but not the temperature.
      d[i, j] = Material.density_T(T=Material.T_reference)*(Vs_start[i, j]/Vs[i, j]);
    lambda[i,j] =Material.thermalConductivity_T(T=Ts[i, j]);
    cp[i,j] =Material.specificHeatCapacityCp_T(T=Ts[i, j]);
      d_volavg[i, j] = Material.density_T(T=Ts[i, j])*Vs[i, j]/V_nodes;
    lambda_volavg[i,j] =lambda[i, j]*Vs[i, j]/V_nodes;
    cp_volavg[i,j] =cp[i, j]*Vs[i, j]/V_nodes;
  end for;
end for;
  d_effective = sum(d_volavg);
  lambda_effective = sum(lambda_volavg);
  cp_effective = sum(cp_volavg);
R_cond_axial =length/(lambda_effective*pi*(r_outer^2 - r_inner^2));
// A solid rod (r_inner = 0): centre to surface for uniform generation, as Resistances.Heat.Cylinder.
R_cond_radial =noEvent(if r_inner < Modelica.Constants.eps then 1/(4*pi*lambda_effective*length) else log(r_outer/r_inner)/(2*pi*
    lambda_effective*length));
  annotation (
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}}), graphics={
        Line(
          points={{-80,-80},{-20,-80}},
          color={0,0,0},
          arrow={Arrow.None,Arrow.Filled}),
        Line(
          points={{-80,-80},{-80,-20}},
          color={0,0,0},
          arrow={Arrow.None,Arrow.Filled}),
        Text(
          extent={{-104,-18},{-78,-40}},
          textColor={0,0,0},
          textString="z"),
        Text(
          extent={{-42,-76},{-16,-98}},
          textColor={0,0,0},
          textString="r"),
      Text(
        extent={{-12,-4},{12,-22}},
        textColor={0,0,0},
        fontName="Cambria Math",
        fontSize=48,
        textString="i, j"),
      Ellipse(
        extent={{4,4},{-4,-4}},
        fillColor={255,0,0},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None),
      Ellipse(
        extent={{64,4},{56,-4}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
      Ellipse(
        extent={{-56,4},{-64,-4}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
      Ellipse(
        extent={{4,64},{-4,56}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
      Ellipse(
        extent={{4,-56},{-4,-64}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
      Text(
        extent={{42,-4},{82,-22}},
        textColor={0,0,0},
        fontName="Cambria Math",
        fontSize=48,
        textString="i+1, j"),
      Text(
        extent={{-18,58},{18,40}},
        textColor={0,0,0},
        fontName="Cambria Math",
        fontSize=48,
        textString="i, j+1"),
      Text(
        extent={{-18,-62},{18,-80}},
        textColor={0,0,0},
        fontName="Cambria Math",
        fontSize=48,
        textString="i, j-1"),
      Text(
        extent={{-78,-4},{-38,-22}},
        textColor={0,0,0},
        fontName="Cambria Math",
        fontSize=48,
        textString="i-1, j")}),
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}}),
        graphics={
        Rectangle(
          extent={{-50,54},{52,-52}},
          pattern=LinePattern.None,
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),                                                             Text(
          extent={{54,-56},{146,-100}},
          textColor={28,108,200},
          textString="%name"),
      Ellipse(
        extent={{2,2},{-2,-2}},
        fillColor={255,0,0},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None),
      Ellipse(
        extent={{2,-38},{-2,-42}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
        Text(
          extent={{-30,-46},{-22,-52}},
          textColor={0,0,0},
          textString="r"),
        Line(
          points={{-42,-44},{-22,-44}},
          color={0,0,0},
          arrow={Arrow.None,Arrow.Filled}),
        Text(
          extent={{-50,-24},{-44,-30}},
          textColor={0,0,0},
          textString="z"),
        Line(
          points={{-42,-44},{-42,-24}},
          color={0,0,0},
          arrow={Arrow.None,Arrow.Filled}),
      Ellipse(
        extent={{42,2},{38,-2}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
      Ellipse(
        extent={{2,42},{-2,38}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
      Ellipse(
        extent={{-38,2},{-42,-2}},
        fillColor={28,108,200},
        fillPattern=FillPattern.Solid,
        pattern=LinePattern.None,
        lineColor={0,0,0}),
        Line(
          points={{20,-20},{20,0},{20,20},{-20,20},{-20,-20},{20,-20}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5)}));
end Partial_FDCond_Cylinder;
