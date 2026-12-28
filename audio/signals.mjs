// Mechanical voices and enemy warnings. One 22.05 kHz mono bank per machine.
// The cue layout matches music.gd. Render with node signals.mjs --render.
import {writeFileSync} from "node:fs"
const sr=22050,{PI,sin,tanh,exp,cos,min,round}=Math,tau=2*PI
const durations=[1.54,.37,.62,.86,1.42,.3,.43,1.22]
function render(wave){
 const hz=[234,67,84,219,92,57,188,115,74][wave/5]
 let seed=123+wave,low=0,prev=0
 const samples=[]
 for(const [id,len] of durations.entries()){
   const frames=round(sr*len)
   for(let j=0;j<frames;j++){
     const t=j/sr,u=j/frames
     seed=(Math.imul(seed,1664525)+1013904223)>>>0
     const noise=seed/2147483648-1
     low+=.15*(noise-low)
     const high=noise-prev
     prev=noise
     const ring=tau*hz*t
     const p=ring*[1,1.8,1.3,1.55,1.2,.72,2,1.35][id]*(1+(id===4?-.48:id===1?.4:id===7?.24:-.16)*u)
     const hit=sin(285*t+14*(1-exp(-59*t)))*exp(-9*t)
     const strike=(sin(p*3.1)+.52*sin(p*5.87)+.36*noise)*exp(-14*t)
     let x=0
     switch(wave){
       case 5: // pneumatic press
         x=tanh(1.7*sin(p+low*.7)+.63*sin(p*1.52))*(.55+.28*sin(67*t))+low*1.8*sin(9*t)**6
         break
       case 10: // gearbox and turbo intake
         x=.56*sin(p+.58*sin(p*1.5))+.31*sin(p*(2.3+u))+low*.8+high*.19*sin(58*t)
         break
       case 15: // detuned spectral chorus
         x=.4*sin(p+sin(p*1.99)*1.78)+.3*sin(p*1.012)+.23*sin(p*1.502)+low*sin(t*24)
         break
       case 20: // reactor telemetry
         x=.5*sin(p)+.31*sin(p*2.03)+.23*noise*sin(t*39)**12+.38*sin(5*p)*sin(11*t)**8
         break
       case 25: // reversing field and steel plates
         x=.52*sin(p+3*sin(t*17))+.42*sin(p*1.012)+.2*sin(4*p)+.53*strike+(.4*low+.2*sin(13*p))*sin(t*12)**6
         break
       case 30: // beating resonators
         x=(sin(p+.53*sin(3*p))+.52*sin(1.504*p)+.44*sin(1.018*p))*(.43+.23*cos(t*30))
         break
       case 35: // alternating twin resonances
         x=.48*sin(p+.63*sin(p*2.03))*(.7+.5*sin(25*t))+.45*sin(1.5*p+.83*sin(2*p))*(.7-.5*sin(t*25))+.18*low
         break
       case 40: // distorted digital call and response
         x=.46*sin(p+sin(2.04*p))+.32*sin(2.02*p)+.4*sin(6*p)*sin(17*t)**6+.38*sin(9*p)*cos(17*t)**6+low*.42
         break
     }
     if(id===0)x+=.7*hit+.42*strike
     if(id===1)x=.6*x+.4*sin(p*2.04)*(.65+.35*sin(t*40))
     if(id===2)x=x*.69+hit+.37*strike+.42*noise*exp(-9*t)
     if(id===3)x=.6*x+.38*sin(p*3.58)+.4*noise*(1-.5*cos(t*59))+hit
     if(id===4)x+=.87*hit+.27*noise*exp(-5*t)+.38*low
     if(id===5)x=.27*x+.78*hit+.38*strike
     if(id===6)x=.47*x+.27*sin(p*2.55)
     if(id===7)x+=.35*sin(2.05*p)*sin(piBeat(t))**4+.52*hit
     if(!wave){
       if(id===0)x=.73*sin(ring*(.5+.22*u))+.38*low
       if(id===1)x=.62*sin(ring*2.14)+.51*sin(ring*3.19)
       if(id===2)x=.52*strike+.68*hit+.42*sin(ring*.77)
       if(id===3)x=.46*noise+.52*low+.38*sin(ring*(1-.34*u))
     }
     const env=min(1,j/100)*(1-u)**([.72,.8,1.88,1.18,1.25,1.82,.81,.65][id])
     samples.push(round(tanh(x*1.2)*env*26800))
   }
 }
 const b=Buffer.alloc(samples.length*2+44)
 b.write("RIFF");b.writeUInt32LE(b.length-8,4);b.write("WAVEfmt ",8);b.writeUInt32LE(16,16)
 b.writeUInt16LE(1,20);b.writeUInt16LE(1,22);b.writeUInt32LE(sr,24);b.writeUInt32LE(sr*2,28)
 b.writeUInt16LE(2,32);b.writeUInt16LE(16,34);b.write("data",36);b.writeUInt32LE(samples.length*2,40)
 samples.forEach((v,i)=>b.writeInt16LE(v,44+i*2))
 writeFileSync(new URL("signals"+wave+".wav",import.meta.url),b)
}
function piBeat(t){return 9*PI*t}
if(process.argv.includes("--render"))for(let w=0;w<=40;w+=5)render(w)
