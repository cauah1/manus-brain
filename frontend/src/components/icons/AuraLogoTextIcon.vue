<template>
  <svg xmlns="http://www.w3.org/2000/svg" :width="width" :height="height" viewBox="0 0 88 38" fill="none">
    <text x="44" y="22" font-family="ui-serif, Georgia, serif" font-size="24" font-weight="600" fill="var(--logo-color)" text-anchor="middle" dominant-baseline="middle">
      Aura
    </text>
  </svg>
</template>

<script setup lang="ts">
defineProps({
  width: {
    type: [String, Number],
    default: 88
  },
  height: {
    type: [String, Number],
    default: 38
  }
})
</script>
