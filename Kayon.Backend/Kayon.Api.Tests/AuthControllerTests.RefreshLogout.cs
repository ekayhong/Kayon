using Kayon.Api.Controllers;
using Kayon.Api.DTOs;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Mvc;
using Moq;
using Xunit;
using System.Threading.Tasks;
using Microsoft.Extensions.Options;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Logging;
using Kayon.Api.Models;
using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using System.Collections.Generic;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Configuration;

namespace Kayon.Api.Tests
{
    public class AuthControllerRefreshLogoutTests
    {
        private readonly Mock<IUserService> _userServiceMock;
        private readonly Mock<IUserAgencyService> _userAgencyServiceMock;
        private readonly Mock<IOptions<JwtSettings>> _jwtSettingsMock;
        private readonly Mock<ILogger<AuthController>> _loggerMock;
        private readonly Mock<IAltchaService> _altchaServiceMock;
        private readonly IMemoryCache _cache;
        private readonly Mock<IConfiguration> _configurationMock;
        private readonly AuthController _controller;

        public AuthControllerRefreshLogoutTests()
        {
            _userServiceMock = new Mock<IUserService>();
            _userAgencyServiceMock = new Mock<IUserAgencyService>();
            _jwtSettingsMock = new Mock<IOptions<JwtSettings>>();
            _jwtSettingsMock.Setup(x => x.Value).Returns(new JwtSettings 
            { 
                SecretKey = "ThisIsAVerySecureSecretKeyForTestingPurposesOnly123456789",
                Issuer = "KayonAPI",
                Audience = "KayonMobile",
                ExpirationInMinutes = 60, 
                RefreshTokenExpirationInDays = 7 
            });
            _loggerMock = new Mock<ILogger<AuthController>>();
            _altchaServiceMock = new Mock<IAltchaService>();
            _cache = new MemoryCache(new MemoryCacheOptions());
            _configurationMock = new Mock<IConfiguration>();
            _controller = new AuthController(
                _userServiceMock.Object,
                _userAgencyServiceMock.Object,
                _jwtSettingsMock.Object,
                _loggerMock.Object,
                _altchaServiceMock.Object,
                _cache,
                _configurationMock.Object);
        }

        [Fact]
        public async Task RefreshToken_WithValidToken_ReturnsNewToken()
        {
            var request = new RefreshTokenRequestDto { RefreshToken = "valid-refresh" };
            var user = new User 
            { 
                Id = "123",
                Email = "test@example.com", 
                IsActive = true, 
                PasswordHash = "hash",
                FirstName = "Test",
                LastName = "User",
                Role = UserRole.Administrator
            };
            _userServiceMock.Setup(s => s.GetByRefreshTokenAsync(request.RefreshToken)).ReturnsAsync(user);
            _userServiceMock.Setup(s => s.SetRefreshTokenAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<System.DateTime>())).ReturnsAsync(true);

            var result = await _controller.RefreshToken(request);

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var okResult = Assert.IsType<OkObjectResult>(actionResult.Result);
            Assert.Equal(200, okResult.StatusCode);
            var apiResponse = Assert.IsType<ApiResponseDto<LoginResponseDto>>(okResult.Value);
            Assert.True(apiResponse.Success);
            Assert.NotNull(apiResponse.Data.AccessToken);
        }

        [Fact]
        public async Task RefreshToken_WithInvalidToken_ReturnsBadRequest()
        {
            var request = new RefreshTokenRequestDto { RefreshToken = "invalid-refresh" };
            _userServiceMock.Setup(s => s.GetByRefreshTokenAsync(request.RefreshToken)).ReturnsAsync((User)null);

            var result = await _controller.RefreshToken(request);

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var badRequest = Assert.IsType<BadRequestObjectResult>(actionResult.Result);
            Assert.Equal(400, badRequest.StatusCode);
            var apiResponse = Assert.IsType<ApiResponseDto<LoginResponseDto>>(badRequest.Value);
            Assert.False(apiResponse.Success);
            Assert.Null(apiResponse.Data);
        }

        [Fact]
        public async Task Logout_WithValidToken_RevokesRefreshToken()
        {
            var userId = "user-id";
            _userServiceMock.Setup(s => s.RevokeRefreshTokenAsync(userId)).ReturnsAsync(true);

            // Configurer un contexte HTTP avec un utilisateur authentifié
            var claims = new List<Claim> { new Claim(ClaimTypes.NameIdentifier, userId) };
            var identity = new ClaimsIdentity(claims, "TestAuth");
            var claimsPrincipal = new ClaimsPrincipal(identity);
            _controller.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = claimsPrincipal }
            };

            var result = await _controller.Logout();

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<object>>>(result);
            var okResult = Assert.IsType<OkObjectResult>(actionResult.Result);
            Assert.Equal(200, okResult.StatusCode);
            var apiResponse = Assert.IsType<ApiResponseDto<object>>(okResult.Value);
            Assert.True(apiResponse.Success);
            _userServiceMock.Verify(s => s.RevokeRefreshTokenAsync(userId), Times.Once);
        }

        [Fact]
        public async Task Logout_WithInvalidToken_ReturnsOk()
        {
            // Simule l'absence d'utilisateur (pas de claims)
            // Dans ce cas, le code ne fait rien et retourne Ok quand même
            // Note: En production, [Authorize] bloquerait cette requête avant d'arriver ici
            
            // Configurer un contexte HTTP avec un utilisateur vide (sans claims)
            var identity = new ClaimsIdentity();
            var claimsPrincipal = new ClaimsPrincipal(identity);
            _controller.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = claimsPrincipal }
            };

            var result = await _controller.Logout();

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<object>>>(result);
            var okResult = Assert.IsType<OkObjectResult>(actionResult.Result);
            Assert.Equal(200, okResult.StatusCode);
            var apiResponse = Assert.IsType<ApiResponseDto<object>>(okResult.Value);
            Assert.True(apiResponse.Success);
            Assert.Equal("Déconnexion réussie", apiResponse.Message);
        }
    }
}
