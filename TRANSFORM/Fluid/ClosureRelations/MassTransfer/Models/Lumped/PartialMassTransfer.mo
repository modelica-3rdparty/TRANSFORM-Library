within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped;
partial model PartialMassTransfer "Base model of mass flow between liquid and vapor"
  extends TRANSFORM.Fluid.Interfaces.Records.Medium_fluidInternal;
  parameter Integer flagIdeal = 0 "= 1 for ideal mass transfer, else 0" annotation (Dialog(tab="Internal Interface"));
  input Medium.ThermodynamicState state "Thermodynamic state"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
   parameter SI.ReynoldsNumber Re_lam(max=Re_turb) = 2300
     "Laminar transition Reynolds number" annotation (Dialog(tab="Advanced"));
   parameter SI.ReynoldsNumber Re_turb(min=Re_lam) = 4000
     "Turbulent transition Reynolds number" annotation (Dialog(tab="Advanced"));
  SI.MassFlowRate m_flow "Mass flow rate";
protected
  final parameter SI.ReynoldsNumber Re_center=0.5*(Re_lam + Re_turb)
    "Re smoothing transition center";
  final parameter SI.ReynoldsNumber Re_width=Re_turb - Re_center
    "Re smoothing transition width";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                                                                Bitmap(extent={{
              -124,-100},{124,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/MassTransfer_alphas.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the models for the mass that passes between the liquid and the vapor of a vessel, for example as bubbles or droplets. It holds the state of one of the two regions.</p>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>m_flow</code> and says which region <code>state</code> belongs to and which direction is positive. The models for bubbles and droplets take the region that the mass leaves, with a positive flow out of it; the models of <code>PhaseInterface</code> take the liquid, with a positive flow into it.</li>
</ul>
</html>"));
end PartialMassTransfer;
