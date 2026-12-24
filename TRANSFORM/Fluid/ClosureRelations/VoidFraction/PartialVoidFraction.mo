within TRANSFORM.Fluid.ClosureRelations.VoidFraction;
partial model PartialVoidFraction "Base void fraction model"
  input SItf.NonDim S=1.0 "Velocity slip ratio, secondary over primary phase" annotation(Dialog(group="Inputs"));
  input SI.QualityFactor x_abs "Absolute mass quality of secondary phase" annotation(Dialog(tab="Internal Interface"));
  input SI.Density rho_p "Primary phase density (e.g., liquid density)" annotation(Dialog(tab="Internal Interface"));
  input SI.Density rho_s "Secondary phase density (e.g., vapor density)" annotation(Dialog(tab="Internal Interface"));
  SItf.VoidFraction alphaV "Void fraction";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the void fraction models: the share of the flow area that the secondary phase, for example the vapor, takes. A class that extends it gives <code>alphaV</code> from the quality, the two densities and the slip ratio.</p>
<h4>Use</h4>
<ul>
<li><code>x_abs</code> is the share of the secondary phase in the mass flow rate, between 0 and 1. It is not the thermodynamic quality, which leaves this range in subcooled liquid and superheated vapor.</li>
</ul>
</html>"));
end PartialVoidFraction;
