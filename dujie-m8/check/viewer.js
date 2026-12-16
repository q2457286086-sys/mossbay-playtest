const modal = document.querySelector('#lightbox'), photo = modal.querySelector('img'), caption = modal.querySelector('output')
let slides = [], index = 0
function view(i) {
  index = (i + slides.length) % slides.length
  photo.src = slides[index].href
  photo.alt = slides[index].querySelector('img').alt
  caption.textContent = photo.alt + '　' + (index + 1) + ' / ' + slides.length
}
document.querySelectorAll('[data-zoom]').forEach(a => a.addEventListener('click', e => {
  if (!modal.showModal || e.ctrlKey || e.metaKey || e.shiftKey) return
  e.preventDefault()
  slides = [...a.closest('.grid,.sequence').querySelectorAll('[data-zoom]')]
  view(slides.indexOf(a))
  modal.showModal()
}))
modal.querySelector('#prev').onclick = () => view(index-1)
modal.querySelector('#next').onclick = () => view(index+1)
modal.addEventListener('keydown', e => {
  if (e.key==='ArrowLeft') view(index-1)
  if (e.key==='ArrowRight') view(index+1)
})
modal.addEventListener('click',e=>{if(e.target===modal)modal.close()})
