// scripts/deploy.js
const hre = require("hardhat");
const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("🚀 Deploying contracts with the account:", deployer.address);
  console.log("------------------------------------------------------");


  // 1. Deploy GameToken (GMTK)
  const GameToken = await hre.ethers.getContractFactory("GameToken");
  const gameToken = await GameToken.deploy();
  await gameToken.waitForDeployment();
  console.log(`✅ GameToken (GMTK) deployed to: ${gameToken.target}`);

  // 2. Deploy Faucet
  const Faucet = await hre.ethers.getContractFactory("Faucet");
  const faucet = await Faucet.deploy(gameToken.target); // Berikan alamat token ke Faucet
  await faucet.waitForDeployment();
  console.log(`✅ Faucet deployed to: ${faucet.target}`);

  // 3. Deploy CoinFlip
  const CoinFlip = await hre.ethers.getContractFactory("CoinFlip");
  const coinFlip = await CoinFlip.deploy(gameToken.target); // Berikan alamat token ke CoinFlip
  await coinFlip.waitForDeployment();
  console.log(`✅ CoinFlip game deployed to: ${coinFlip.target}`);
  console.log("------------------------------------------------------");


  // --- Post-Deployment Setup ---
  console.log("💰 Funding contracts with initial tokens...");

  // Definisikan jumlah token untuk setiap entitas
  const faucetSupply = ethers.parseUnits("10000", 18); // 10,000 GMTK untuk faucet
  const playerInitialSupply = ethers.parseUnits("500", 18);  // 500 GMTK untuk deployer
  const houseInitialSupply = ethers.parseUnits("5000", 18);  // 5,000 GMTK untuk modal "House"

  // Mint token untuk Faucet
  console.log(`   - Minting ${ethers.formatUnits(faucetSupply, 18)} GMTK for Faucet...`);
  await gameToken.mint(faucet.target, faucetSupply);
  
  // Mint token untuk Deployer (sebagai pemain awal)
  console.log(`   - Minting ${ethers.formatUnits(playerInitialSupply, 18)} GMTK for Deployer/Player...`);
  await gameToken.mint(deployer.address, playerInitialSupply);
  
  // Mint token untuk Kontrak CoinFlip (sebagai modal "House")
  console.log(`   - Minting ${ethers.formatUnits(houseInitialSupply, 18)} GMTK for the House (CoinFlip Contract)...`);
  await gameToken.mint(coinFlip.target, houseInitialSupply);
  
  console.log("------------------------------------------------------");
  console.log("📊 Verifying initial balances...");

  // Verifikasi saldo akhir
  const faucetBalance = await gameToken.balanceOf(faucet.target);
  const houseBalance = await gameToken.balanceOf(coinFlip.target);
  const playerBalance = await gameToken.balanceOf(deployer.address);

  console.log(`   - Faucet balance: ${ethers.formatUnits(faucetBalance, 18)} GMTK`);
  console.log(`   - CoinFlip House balance: ${ethers.formatUnits(houseBalance, 18)} GMTK`);
  console.log(`   - Player (Deployer) balance: ${ethers.formatUnits(playerBalance, 18)} GMTK`);
  console.log("------------------------------------------------------");
  console.log("🎉 Deployment and setup complete! 🎉");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});