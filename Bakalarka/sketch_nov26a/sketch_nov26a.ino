#include <Servo.h>
#include <Wire.h>
#include <VL53L1X.h>
 
VL53L1X sensor;
volatile boolean flag1 = false;  // vsetky premenne ku ktorym sa pristupuje v ISR musia byt typu volatile
volatile unsigned long CP = 0;
unsigned long CP2 = 0;
unsigned long CP3 = 0;
unsigned long EC = 0;
 
long duration;
double distance;
int ControlMode=1000;
int RolloverThreshold=10;
int IRalt=0,USalt=0;
 
int i=0;
int j=0;
 
Servo esc;
#define trigPin 13
#define echoPin 12
#define powerpin 6
#define IRpin 0
 
// Nastavenie prerusenia pri zhode casovaca T2 s komaparacnym registrom OCR2A
void setISR(){
    TCCR2A = 0;     // cely register TCCR2A na 0x0000000
    TCCR2B = 0;
    TCNT2  = 0;//initialize counter value to 0
    TCCR2A |= (1 << WGM21); // nastavi casovac 2 na CTC mod (porovnanie)
    TCCR2B |= (1 << CS20 |  (1 << CS22)); // nastavi delic Fcpu na64
 
    OCR2A   = 249; // hodnota komparacneho registra, pri ktorej sa spusti prerusenie
    TIMSK2 |= (1 << OCIE2A); // Povoli CTC prerusenia       
    sei(); //  povoli globalne prerusenia
}
 
 
void releReset(){
  digitalWrite(powerpin, LOW);
  delay(3000);
  digitalWrite(powerpin, HIGH);
  
  //esc.write(0);
  //delay(1000);
  //esc.write(60);
  //delay(5000);
  delay(1000);
  esc.writeMicroseconds(900);
  delay(5000);
  esc.writeMicroseconds(1200);
  delay(1000);
  esc.writeMicroseconds(1100);
}
 
void releOff(){
  digitalWrite(powerpin, LOW);
  
}
 
void setup() {
  esc.attach(9);
  Serial.begin(115200);
  Serial.setTimeout(5);
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);
  pinMode(powerpin, OUTPUT);
  Serial.println("9010,0,0,0,0");
  releReset();
  //tof start
  Wire.begin();
  Wire.setClock(400000); // use 400 kHz I2C
 
  sensor.setTimeout(500);
  if (!sensor.init())
  {
    Serial.println("Failed to detect and initialize sensor!");
    while (1);
  }
  sensor.setDistanceMode(VL53L1X::Long);
  //sensor.setMeasurementTimingBudget(15000);
  sensor.setMeasurementTimingBudget(10000);
  sensor.startContinuous(15);
//tof end
  
  Serial.println("9020,0,0,0,0");
  setISR();  // vykona nastavenie preruseni
 
}
 
void loop() {
//Serial.println(TCNT2,BIN);
    if (CP>=RolloverThreshold)
        {
          EC++;
          CP=0;
          //n*20ms routine
          CP3=micros();
          
          esc.writeMicroseconds(ControlMode);
 
          //MEASUREMENT IR
          IRalt = sensor.read();//analogRead( IRpin );
//          //MEASUREMENT US
          USalt = IRalt;
//          digitalWrite(trigPin, LOW);  // Added this line
//          delayMicroseconds(2); // Added this line
//          digitalWrite(trigPin, HIGH);
//          delayMicroseconds(10);
//          digitalWrite(trigPin, LOW);
//          duration = pulseIn(echoPin, HIGH,5000);
//          if (duration != 0)
//            {USalt = (int)((double)duration/2.0/ 29.1);}
//            else
//            {USalt = 0;}
//          
          
 
          
          
          
          // SERIAL READ
          String srecX =  Serial.readStringUntil('x');
          int recX = srecX.toInt();
          
          if (recX == 3010)
            {
              Serial.println("3010,0,0,0,0");
              releReset();
              ControlMode=1000;
              Serial.println("3020,0,0,0,0");
              }
          if (recX == 4010)
            {
              Serial.println("4010,0,0,0,0");
              releOff();
              ControlMode=1000;
              Serial.println("4020,0,0,0,0");
              }
          if (recX == 5001)
            {
              Serial.println("5001,0,0,0,0");
              RolloverThreshold=10;
              Serial.println("5010,0,0,0,0");
              }
          if (recX == 5002)
            {
              Serial.println("5002,0,0,0,0");
              RolloverThreshold=20;
              Serial.println("5020,0,0,0,0");
              }
           
          if (recX == 5003)
            {
              Serial.println("5003,0,0,0,0");
              RolloverThreshold=30;
              Serial.println("5030,0,0,0,0");
              }
          
          
          if (recX == 5004)
            {
              Serial.println("5004,0,0,0,0");
              RolloverThreshold=40;
              Serial.println("5040,0,0,0,0");
              }
 
 
           if (recX == 5005)
            {
              Serial.println("5005,0,0,0,0");
              RolloverThreshold=50;
              Serial.println("5050,0,0,0,0");
              }
 
          
          if (recX >= 1000 & recX <= 2000)
            {
              ControlMode=recX;
            }
              ControlMode=constrain(ControlMode,1000,2000);//zbytocne
              Serial.print(EC);
              Serial.print(",");
              Serial.print(ControlMode);
              Serial.print(",");
              Serial.print(IRalt);
              Serial.print(",");
              Serial.println(USalt);
              EC=0;
              //}
          
          
           CP2=CP3;
          
          
        }
       
  
  }
 
 
ISR(TIMER2_COMPA_vect){ // servisna rutina sa spusti okamzite po preruseni
  CP++; // inkrementuje pocitadlo dalsie, lebo ma krepe timery
 
  
}
