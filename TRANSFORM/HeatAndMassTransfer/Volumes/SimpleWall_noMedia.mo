within TRANSFORM.HeatAndMassTransfer.Volumes;
model SimpleWall_noMedia "Lumped plane wall model with properties as inputs"
  import Modelica.Fluid.Types.Dynamics;
  input SI.Length th "Wall thickness"
    annotation (Dialog(group="Inputs"));
  input SI.Area surfaceArea "Surface area for heat transfer"
    annotation (Dialog(group="Inputs"));
  extends BaseClasses.PartialVolume_noMedia(
    final V=th*surfaceArea,
    d=7763,
    cp=0.3986*T + 341.74);
  input SI.ThermalConductivity lambda=-0.0469*min(if exposeState_a == exposeState_b then T else 0.5*(port_a.T + port_b.T), 1073.15) + 76.813 "Thermal conductivity, the default resembles that of carbon steel"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalResistance R=th/(lambda*surfaceArea) "Thermal resistance"
    annotation (Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gen=0 "Internal heat generation"
    annotation (Dialog(group="Inputs"));
  // Advanced
  parameter Boolean exposeState_a=false
    "= true to define T at port_a, false to define Q_flow"
    annotation (Dialog(group="Model Structure", tab="Advanced"));
  parameter Boolean exposeState_b=false
    "= true to define T at port_b, false to define Q_flow"
    annotation (Dialog(group="Model Structure", tab="Advanced"));
  // No start temperature at the ports: beside a volume it would replace the start value of that volume
  Interfaces.HeatPort_Flow port_a "Heat port at one face of the wall" annotation (Placement(
        transformation(extent={{-110,-10},{-90,10}}), iconTransformation(extent=
           {{-110,-10},{-90,10}})));
  Interfaces.HeatPort_Flow port_b "Heat port at the opposite face of the wall" annotation (Placement(
        transformation(extent={{90,-10},{110,10}}), iconTransformation(extent={
            {90,-10},{110,10}})));
equation
  Ub = port_a.Q_flow + port_b.Q_flow + Q_gen;
  if exposeState_a and exposeState_b then
    port_a.T = T;
    port_b.T = T;
  elseif exposeState_a and not exposeState_b then
    port_a.T = T;
    port_b.Q_flow = (port_b.T - T)/R;
  elseif not exposeState_a and exposeState_b then
    port_a.Q_flow = (port_a.T - T)/R;
    port_b.T = T;
  else
    port_a.Q_flow = (port_a.T - T)*2/R;
    port_b.Q_flow = (port_b.T - T)*2/R;
  end if;
  annotation (Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}})), Icon(coordinateSystem(preserveAspectRatio=false,
          extent={{-100,-100},{100,100}}), graphics={
        Ellipse(
          extent={{-92,30},{-108,-30}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_a),
        Ellipse(
          extent={{108,30},{92,-30}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_b),
        Rectangle(
          extent={{-80,80},{80,-80}},
          lineColor={0,0,0},
          fillColor={175,175,175},
          fillPattern=FillPattern.Solid)}),
    Documentation(info="<html>
<p>Plane wall with one temperature, between two heat ports, whose density, specific heat capacity and thermal conductivity are inputs. <code>SimpleWall</code> takes the properties from a material package instead.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The mass of the wall is fixed: its size at the start of the run times <code>d</code> at the start. A <code>th</code>, <code>surfaceArea</code> or <code>d</code> that changes during the run neither adds nor removes material.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>cp</code> and <code>lambda</code> are inputs, so they can be expressions of the wall temperature <code>T</code>. With one of <code>exposeState_a</code> and <code>exposeState_b</code> true, <code>T</code> is the temperature of that port: write <code>lambda</code> with the mean of the two ports, as the default does. Give <code>d</code> as the density at the size that <code>th</code> and <code>surfaceArea</code> give. The heat capacity of the wall is <code>m*cp</code> at each moment, also where <code>cp</code> depends on <code>T</code>, as the default does. <code>U = m*cp*(T - T_reference)</code> is then not the stored energy, whose changes are the integral of <code>Ub</code>.</li>
<li>Give <code>d</code>, <code>cp</code> and <code>lambda</code> for the material of the wall. The defaults are those of <a href=\"modelica://TRANSFORM.Media.Solids.CustomSolids.Lambda_fT_d_7763_cp_fT\">Lambda_fT_d_7763_cp_fT</a>.</li>
<li><code>R</code> is split between the ports as in <code>SimpleWall</code>.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/Volumes/SimpleWall_noMedia.html\">Solid volumes and walls with one temperature</a> (web page).</p>
</html>"));
end SimpleWall_noMedia;
