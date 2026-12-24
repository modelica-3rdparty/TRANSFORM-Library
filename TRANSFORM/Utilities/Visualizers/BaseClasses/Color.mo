within TRANSFORM.Utilities.Visualizers.BaseClasses;
type Color = Integer[3] (each min=0, each max=255) "Color as red, green and blue"
  annotation (choices(
      choice={0,0,0} "Black",
      choice={80,80,80} "Dark gray",
      choice={160,160,160} "Gray",
      choice={220,220,220} "Light gray",
      choice={255,255,255} "White",
      choice={255,0,0} "Red",
      choice={255,140,0} "Orange",
      choice={255,255,0} "Yellow",
      choice={0,150,0} "Green",
      choice={0,170,170} "Teal",
      choice={0,0,255} "Blue",
      choice={130,0,160} "Purple"),
    Documentation(info="<html>
<p>Color of a line or an area, as the shares of red, green and blue. The list in the parameter window holds common colors; any other three numbers from 0 to 255 can be typed.</p>
</html>"));
