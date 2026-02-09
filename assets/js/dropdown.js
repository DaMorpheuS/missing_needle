export const Dropdown = {
  mounted() {
    this.handleClick = (e) => {
      const dropdown = this.el
      const isClickInside = dropdown.contains(e.target)
      
      if (!isClickInside && dropdown.classList.contains("dropdown-open")) {
        dropdown.querySelector('[tabindex="0"]').focus()
        dropdown.querySelector('[tabindex="0"]').blur()
      }
    }
    
    document.addEventListener("click", this.handleClick)
  },
  
  destroyed() {
    document.removeEventListener("click", this.handleClick)
  }
}
