import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["rows", "row", "template", "cost", "destroy", "budget"]

  // 画面を開いたとき、欄が1つもなければ1つ出す
  connect() {
    if (this.rowTargets.length === 0) this.add()
  }

  // ひな形をコピーして、欄を1つ増やす
  add() {
    const html = this.templateTarget.innerHTML.replaceAll("NEW_RECORD", Date.now())
    this.rowsTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    const row = event.target.closest("[data-spots-target='row']")

    if (row.dataset.persisted === "true") {
      // 保存済みの欄は「削除する」の印をつけて隠す
      row.querySelector("[data-spots-target='destroy']").value = "1"
      row.classList.add("d-none")
    } else {
      row.remove()
    }
    this.sum()
  }

  // 費用の合計を、予算の欄に入れる
  sum() {
    const costs = this.costTargets
      .filter((input) => !input.closest("[data-spots-target='row']").classList.contains("d-none"))
      .filter((input) => input.value !== "")
      .map((input) => Number(input.value))

    if (costs.length > 0) {
      this.budgetTarget.value = costs.reduce((total, cost) => total + cost, 0)
    }
  }
}