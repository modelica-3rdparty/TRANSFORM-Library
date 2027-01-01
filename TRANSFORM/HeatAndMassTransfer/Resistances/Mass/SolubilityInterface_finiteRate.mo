within TRANSFORM.HeatAndMassTransfer.Resistances.Mass;
model SolubilityInterface_finiteRate
  "Solubility model at a phase interface that takes up and releases a substance at a limited speed"
  parameter Integer nC=1 "# of substances";
  parameter Real nb[nC](each max=3)=fill(1, nC)
    "Exponent on port_b.C/Kb, e.g. 2 for Sieverts' law";
  input SI.Area surfaceArea "Area of the interface"
    annotation (Dialog(group="Inputs"));
  input Real ks[nC]
    "Speed of the uptake: molar flow per area and port_a.C/Ka, e.g. in mol/(m2.s.Pa)"
    annotation (Dialog(group="Inputs"));
  input Real Ka[nC]=fill(1, nC)
    "Solubility coefficient at port_a, e.g. Henry's law"
    annotation (Dialog(group="Inputs"));
  input Real Kb[nC]=fill(1, nC)
    "Solubility coefficient at port_b, e.g. Sieverts' law"
    annotation (Dialog(group="Inputs"));
  Interfaces.MolePort_Flow port_a(nC=nC) "Mole port on one side of the interface" annotation (Placement(transformation(
          extent={{-80,-10},{-60,10}}), iconTransformation(extent={{-80,-10},{-60,
            10}})));
  Interfaces.MolePort_Flow port_b(nC=nC) "Mole port on the other side of the interface" annotation (Placement(transformation(
          extent={{60,-10},{80,10}}), iconTransformation(extent={{60,-10},{80,
            10}})));
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
equation
  port_a.n_flow + port_b.n_flow = zeros(nC);
  for i in 1:nC loop
    port_a.n_flow[i] = surfaceArea*ks[i]*(port_a.C[i]/Ka[i] -
      TRANSFORM.Math.regExponent_cinterp(port_b.C[i]/Kb[i], 1e-10, nb[i]));
  end for;

  annotation (
    defaultComponentName="interface",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Bitmap(extent={{-70,-70},{70,70}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/resistanceMass.png"),
        Bitmap(extent={{-40,-100},{40,-30}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/SolubilityInterface.jpg"),
        Text(
          extent={{-150,92},{150,52}},
          textString="%name",
          visible=showName,
          textColor={0,0,255})}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p><code>SolubilityInterface</code> with a limited speed of uptake and release. A gas such as hydrogen has to split into atoms before it enters a metal, and the atoms have to find each other before they leave it. On thin metal at low pressure this can be slower than the diffusion through the metal.</p>
<h4>Equations</h4>
<p>For each substance <code>i</code>, with the molar flow rate from <code>port_a</code> to <code>port_b</code>:</p>
<pre>n_flow[i] = surfaceArea*ks[i]*(port_a.C[i]/Ka[i] - (port_b.C[i]/Kb[i])^nb[i])</pre>
<p>For hydrogen and a metal at <code>port_b</code> with <code>nb = 2</code>, <code>ks</code> is the dissociation coefficient and <code>ks/Kb^2</code> the recombination coefficient.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>A large <code>ks</code> gives the equilibrium of <code>SolubilityInterface</code>, and <code>ks = 0</code> a closed surface.</li>
<li>Each substance enters and leaves by itself: molecules of two different atoms, such as HD, do not form.</li>
<li><code>ks</code> depends on the state of the surface (oxide, dirt, traps) as much as on the metal. Take it from a measurement on a similar surface.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The coefficients belong to what the ports count. When the ports count atoms and the coefficient of the literature counts molecules of two atoms, <code>ks</code> is twice that coefficient.</li>
<li>With a wall of thickness <code>L</code> and diffusion coefficient <code>D</code> behind the surface and the pressure <code>p</code> before it, the number <code>W = ks*L*sqrt(p)/(D*Kb)</code> tells which one sets the flow: the wall when <code>W</code> is far above 1, the surface when it is far below 1.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/Resistances/Mass/SolubilityInterface_finiteRate.html\">Resistances for diffusion and mass transfer</a> (web page).</p>
</html>"));
end SolubilityInterface_finiteRate;
