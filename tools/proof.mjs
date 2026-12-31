import esbuild from 'esbuild'
import { chromium } from 'playwright-core'
const browser = await chromium.launch({ channel: 'chrome', headless: true })
try {
  const page = await browser.newPage({
    locale: process.env.GAME_LANG || 'zh',
    viewport: { width: 1340, height: 1040 },
  })
  const js = await esbuild.build({
    stdin: {
      contents: `
 import {makeLogo,makeVS} from './src/logo.js'
 import {drawFighter} from './src/fighters.js'
 import {letters} from './src/pixels.js'
 const cv=document.createElement('canvas')
 cv.width=448;cv.height=380;cv.style='width:1344px;image-rendering:pixelated'
 document.body.style='margin:0;background:#06332d;'
 document.body.append(cv)
 let c=cv.getContext('2d'); c.imageSmoothingEnabled=false
 c.drawImage(makeLogo(),70,4)
 c.drawImage(makeVS(),330,1)
 const args=${JSON.stringify(process.argv.slice(2))}
 if(args.length>0) {
 for(let i=0;i<args.length;i++){
   const x=105+(i%2)*224,y=Math.floor(i/2)*106+159
   drawFighter(c,args[i],'idle',0,x,y,1,1)
   letters(c,args[i],x-71,y-90,1,'#cfff26')
 }
 }else{
 for(let i=0;i<3;i++){
   const y=154+i*104
   const pose=['idle','punch','hurt'][i]
   drawFighter(c,'rust',pose,0,109,y,1,1)
   drawFighter(c,'moonbit',pose,0,334,y,1,-1)
 }
 }
 window.ready=true`,
      resolveDir: process.cwd(),
    },
    bundle: true,
    write: false,
  })
  page.on('pageerror', (err) => console.error(err))
  await page.addScriptTag({ content: js.outputFiles[0].text })
  await page.screenshot({ path: '.cache/proof.png', fullPage: true })
} finally {
  await browser.close()
}
