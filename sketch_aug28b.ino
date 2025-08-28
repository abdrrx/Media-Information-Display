#include <LiquidCrystal.h>
LiquidCrystal lcd(7, 6, 5, 4, 3, 2);

String inLine, title="(no media)", artist="";
unsigned long lastScroll=0; int scrollIdx=0;

String fit16(const String &s){ String o=s; if((int)o.length()>16) return o.substring(0,16); while((int)o.length()<16)o+=" "; return o; }

void setup(){
  lcd.begin(16,2);
  lcd.clear(); lcd.print("Now Playing");
  Serial.begin(9600);
}

void loop(){
  while(Serial.available()){
    char c = Serial.read();
    if(c=='\n'){
      int p1=inLine.indexOf('|'), p2=inLine.indexOf('|',p1+1), p3=inLine.indexOf('|',p2+1);
      if(p1>0 && p2>p1 && p3>p2){
        title  = inLine.substring(0,p1);
        artist = inLine.substring(p1+1,p2);
        lcd.setCursor(0,1);
        lcd.print(fit16(artist.length()? artist : "Now Playing (win)"));
        scrollIdx=0;
      }
      inLine="";
    } else if(c!='\r' && c>=32 && c<=126) inLine+=c;
  }

  if(millis()-lastScroll>=250){
    lastScroll=millis();
    String t=title;
    if(t.length()<=16){ lcd.setCursor(0,0); lcd.print(fit16(t)); }
    else{
      String gap="   ", looped=t+gap+t;
      int start=scrollIdx%looped.length();
      String view=(start+16<= (int)looped.length())? looped.substring(start,start+16)
                    : looped.substring(start)+looped.substring(0,(start+16)%looped.length());
      lcd.setCursor(0,0); lcd.print(view);
      scrollIdx++;
    }
  }
}
