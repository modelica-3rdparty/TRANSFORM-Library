within TRANSFORM.Utilities.Visualizers;
model DynamicGraph "Graph of one variable over time in the diagram"
  parameter Boolean use_port=false "= true to plot u, false to plot y_var"
    annotation (choices(checkBox=true));
  input Real y_var=0 "Variable to plot with use_port = false"
    annotation (Dialog(enable=not use_port));
  parameter String y_name="VariableName" "Name of the variable on the vertical axis"
    annotation (Dialog(group="Layout"));
  parameter String Unit="[-]" "Unit of the variable on the vertical axis"
    annotation (Dialog(group="Layout"));
  parameter Integer[3] color={50,205,50} "Line color" annotation (Dialog(group="Layout"),
      choices(
      choice={255,0,0} "Red",
      choice={255,230,0} "Yellow",
      choice={0,0,255} "Blue",
      choice={50,205,50} "Green",
      choice={255,255,255} "White"));
  parameter Real y_min=0 "Lower end of the vertical axis"
    annotation (Dialog(group="Scaling"));
  parameter Real y_max(min=y_min + Modelica.Constants.eps) = 1
    "Upper end of the vertical axis"
    annotation (Dialog(group="Scaling"));
  parameter Modelica.Units.SI.Time t_start=0 "Start time of the graph"
    annotation (Dialog(group="Scaling"));
  parameter Modelica.Units.SI.Time t_end=1 "End time of the graph"
    annotation (Dialog(group="Scaling"));
  parameter SI.Time dt(min=Modelica.Constants.eps) = (t_end - t_start)/100
    "Time between two points of the curve" annotation (Dialog(group="Scaling"));
  parameter SI.Time tau=0.01
    "Time constant that smooths the curve, 0 for none"
    annotation (Dialog(group="Numerics"));
  Modelica.Blocks.Interfaces.RealInput u = u_aux if use_port
    "Variable to plot with use_port = true" annotation (Placement(transformation(extent={{-70,30},{-30,70}}),
        iconTransformation(extent={{-42,44},{-30,56}})));
  // Drawn by the icon, so not protected: tools do not store protected variables, and the graph stayed empty.
  final parameter Real x[nPoints]={1 + 99*(i - 1)*dt/(t_end - t_start) for i in 1:nPoints}
    "x-positions of line points";
  Real y[nPoints] "y-positions of line points";
  Real f "Horizontal position of the cover-rectangle";
protected
  final parameter Integer nPoints=integer((t_end - t_start)/dt + 1 + 1e-6)
    "Number of points";
  Integer iPoint(start=0, fixed=true) "Number of the present point";
  Real u_int "Value to be displayed";
  Real u_aux "Auxilliary variable";
  Real y_int "y-position of the displayed value";
initial equation
  if tau > 0 then
    u_int = u_aux;
  end if;
  for i in 1:nPoints loop
    pre(y[i]) = y_int;
  end for;
equation
  assert(y_max > y_min, "Error: y_max must be greater than y_min.");
  assert(t_end > t_start, "Error: t_end must be greater than t_start");
  if not use_port then
    u_aux = y_var;
  end if;
  if tau > 0 then
    der(u_int) =(u_aux - u_int)/tau;
  else
    u_int = u_aux;
  end if;
  y_int = noEvent(min(max(u_int, y_min), y_max) - y_min)*100/(y_max - y_min);
  when sample(t_start, dt) then
    iPoint = integer((time - t_start)/dt + 0.5) + 1;
    // Points to come hold the present value, so that the line ends there.
    for i in 1:nPoints loop
      y[i] = if i < iPoint then pre(y[i]) else y_int;
    end for;
  end when;
  f = if time <= t_start then 0 else if time >= (t_end - t_start) + t_start
     then 100 else (time - dt - t_start)*100/(t_end - t_start);
  annotation (
    defaultComponentName="graph",
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-30,-10},{110,120}}),
        graphics={
        Rectangle(
          extent={{-30,102},{110,-10}},
          lineColor={135,135,135},
          fillColor={221,222,223},
          fillPattern=FillPattern.VerticalCylinder),
        Rectangle(
          extent={{0,100},{100,0}},
          lineColor={27,36,42},
          fillColor={27,36,42},
          fillPattern=FillPattern.Solid),
        Line(
          points=DynamicSelect({{0,0},{50,52},{70,40},{100,100}}, [x,y]),
          color=DynamicSelect({0,131,169}, color),
          pattern=LinePattern.Solid,
          thickness=0.5),
        Rectangle(
          extent=DynamicSelect({{0,100},{100,0}}, {{f,100},{100,0}}),
          pattern=LinePattern.Solid,
          lineColor={27,36,42},
          fillColor=DynamicSelect({27,36,42}, {27,36,42}),
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-8,-2},{10,-8}},
          textColor={27,36,42},
          textString=String(t_start, format="1.0f")),
        Text(
          extent={{90,-2},{108,-8}},
          textColor={27,36,42},
          textString=String(t_end, format="1.0f")),
        Text(
          extent={{-2,94},{-30,100}},
          textColor={27,36,42},
          horizontalAlignment=TextAlignment.Right,
          textString=String(y_max, format="1.0f")),
        Text(
          extent={{-30,6},{-2,0}},
          textColor={27,36,42},
          horizontalAlignment=TextAlignment.Right,
          textString=String(y_min, format="1.0f")),
        Text(
          extent={{64,-2},{34,-10}},
          textColor={27,36,42},
          textString="Time [s]"),
        Text(
          extent={{44,4},{-44,-4}},
          textColor={27,36,42},
          origin={-20,50},
          rotation=90,
          textString="%y_name"),
        Text(
          extent={{44,4},{-44,-4}},
          textColor={27,36,42},
          origin={-10,50},
          rotation=90,
          textString="%Unit")}),
    Diagram(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-30,-10},{110,120}},
        grid={2,2},
        initialScale=0.1)),
    Documentation(info="<html>
<p>Shows in the diagram, during a simulation, the curve of one variable over the time from <code>t_start</code> to <code>t_end</code>. The variable is <code>y_var</code>, or the signal at the connector with <code>use_port = true</code>.</p>
<h4>Use</h4>
<ul>
<li>The curve has a point every <code>dt</code>. Values below <code>y_min</code> or above <code>y_max</code> are drawn at the edge.</li>
<li><code>tau</code> is the time constant of a filter on the curve, which adds a state. With <code>tau = 0</code> the curve shows the variable itself.</li>
<li>The solver stops at every point, so it takes more steps than without the graph, and results of the model change slightly, within its tolerance. For a run whose results count, leave the graph out or choose a larger <code>dt</code>.</li>
</ul>
</html>"));
end DynamicGraph;
