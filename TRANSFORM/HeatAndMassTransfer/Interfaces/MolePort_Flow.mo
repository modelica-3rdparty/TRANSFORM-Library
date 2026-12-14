within TRANSFORM.HeatAndMassTransfer.Interfaces;
connector MolePort_Flow
  "Generic connector for defined flow variable (e.g., molar flow rate - n_flow)"
  extends MolePort;
  annotation(defaultComponentName = "port_a",
    Documentation(info="<html>
<p>Place it in a component that sets <code>n_flow</code> at the port; <code>MolePort_State</code> is for one that sets <code>C</code>. The two have the same variables and differ only in the icon, which is a guide for the user of the component and not a check; <code>UsersGuide.Connectors</code> shows how to connect them.</p>
<h4>Use</h4>
<ul>
<li>Element <code>i</code> of <code>n_flow</code> and <code>C</code> has to be the same substance in all connected components: the ports carry no names.</li>
<li>A connection makes the concentrations on both sides equal. Where the concentration jumps, as between a fluid and a wall, place <code>Resistances.Mass.SolubilityInterface</code> between them.</li>
</ul>
</html>"), Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}}), graphics={Rectangle(
          extent={{40,80},{80,40}},
          lineColor={0,140,72},
          fillColor={0,140,72},
          fillPattern=FillPattern.Solid),
                                  Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,140,72},
          fillColor={0,140,72},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={Rectangle(
          extent={{-40,40},{40,-40}},
          lineColor={0,140,72},
          fillColor={0,140,72},
          fillPattern=FillPattern.Solid), Text(extent={{-150,110},{150,50}},
            textString="%name")}));
end MolePort_Flow;
