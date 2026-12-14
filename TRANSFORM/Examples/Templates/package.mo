within TRANSFORM.Examples;
package Templates
  extends TRANSFORM.Icons.TemplatePackage;
  annotation (Documentation(info="<html>
<p>Empty packages to copy when you build a system:</p>
<ul><li><code>SimpleImplementation</code>: a model with data and examples</li><li><code>System_Standalone</code>: one system with exchangeable control system and event driver</li><li><code>System_Category</code>: a subsystem that shares a signal bus with others</li></ul>
<p>The subsystem, control system and event driver in them are placeholders without equations. Their examples translate but calculate nothing until you fill them.</p>
</html>"));
end Templates;
